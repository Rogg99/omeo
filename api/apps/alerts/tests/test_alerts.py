"""Bot Telegram d'administration : file d'envoi, échappement, dédoublonnage, rapport financier."""

from __future__ import annotations

from collections.abc import Callable
from datetime import UTC, datetime, timedelta
from typing import Any

import httpx
import pytest

from apps.accounts.models import User
from apps.alerts import finance
from apps.alerts.models import AdminAlert, AlertCategory, DeliveryStatus, Severity
from apps.alerts.services import mask_email, notify, render
from apps.alerts.tasks import daily_finance_report
from apps.billing.models import Channel, Payment, PaymentStatus, Plan, Refund, Subscription, SubscriptionStatus

pytestmark = pytest.mark.django_db

NOW = datetime(2026, 12, 19, 23, 0, tzinfo=UTC)


@pytest.fixture
def telegram(settings: Any, monkeypatch: pytest.MonkeyPatch) -> list[dict[str, Any]]:
    settings.TELEGRAM_BOT_TOKEN = "123:secret"
    settings.TELEGRAM_CHAT_IDS = ["42"]
    sent: list[dict[str, Any]] = []

    def fake_post(url: str, **kwargs: Any) -> httpx.Response:
        sent.append({"url": url, **kwargs["json"]})
        return httpx.Response(200, json={"ok": True})

    monkeypatch.setattr(httpx, "post", fake_post)
    return sent


class TestRender:
    def test_escapes_every_value(self) -> None:
        text = render(severity=Severity.HIGH, title="<b>x</b>", fields=[("Motif", "a & <script>")], path="/approvals")
        assert "&lt;b&gt;x&lt;/b&gt;" in text
        assert "a &amp; &lt;script&gt;" in text
        assert "https://admin.my-omeo.app/approvals" in text

    def test_numbers_actions(self) -> None:
        text = render(severity=Severity.LOW, title="t", actions=["Vérifier", "Approuver"])
        assert "1. Vérifier\n2. Approuver" in text

    def test_masks_email(self) -> None:
        assert mask_email("justin@gmail.com") == "j***@gmail.com"
        assert mask_email("invalide") == "***"


class TestDelivery:
    def test_sends_after_commit(self, telegram: list[dict[str, Any]]) -> None:
        alert = notify(category=AlertCategory.SYSTEM, severity=Severity.LOW, text="bonjour")
        assert alert is not None
        alert.refresh_from_db()
        assert alert.status == DeliveryStatus.SENT
        assert alert.attempts == 1
        assert telegram == [
            {
                "url": "https://api.telegram.org/bot123:secret/sendMessage",
                "chat_id": "42",
                "text": "bonjour",
                "parse_mode": "HTML",
                "link_preview_options": {"is_disabled": True},
            }
        ]

    def test_dedup_within_an_hour(self, telegram: list[dict[str, Any]]) -> None:
        assert notify(category=AlertCategory.SYSTEM, severity=Severity.LOW, text="a", dedup_key="k")
        assert notify(category=AlertCategory.SYSTEM, severity=Severity.LOW, text="a", dedup_key="k") is None
        assert len(telegram) == 1

    def test_skipped_when_not_configured(self, settings: Any) -> None:
        settings.TELEGRAM_BOT_TOKEN = ""
        alert = notify(category=AlertCategory.SYSTEM, severity=Severity.LOW, text="a")
        assert alert is not None
        alert.refresh_from_db()
        assert alert.status == DeliveryStatus.SKIPPED

    def test_client_error_fails_without_leaking_token(self, telegram: Any, monkeypatch: pytest.MonkeyPatch) -> None:
        monkeypatch.setattr(
            httpx, "post", lambda url, **_: httpx.Response(400, json={"ok": False, "description": "chat not found"})
        )
        alert = notify(category=AlertCategory.SYSTEM, severity=Severity.LOW, text="a")
        assert alert is not None
        alert.refresh_from_db()
        assert alert.status == DeliveryStatus.FAILED
        assert alert.last_error == "400 chat not found"
        assert "secret" not in alert.last_error

    def test_long_message_is_truncated(self, telegram: list[dict[str, Any]]) -> None:
        notify(category=AlertCategory.SYSTEM, severity=Severity.LOW, text="x" * 5000)
        assert len(telegram[0]["text"]) == 4096


def pay(user: User, cents: int, paid_at: datetime, **extra: Any) -> Payment:
    fields = {"channel": Channel.GOOGLE_PLAY, "currency": "USD", "status": PaymentStatus.SUCCEEDED, **extra}
    return Payment.objects.create(
        user=user, amount_cents=cents, paid_at=paid_at, external_id=f"p-{Payment.objects.count()}", **fields
    )


class TestFinanceReport:
    def test_counts_the_utc_day(self, make_user: Callable[..., User]) -> None:
        user = make_user()
        pay(user, 999, NOW - timedelta(hours=2))
        pay(user, 2000, NOW - timedelta(hours=1), channel=Channel.WEB)
        pay(user, 500, NOW - timedelta(hours=3), currency="EUR")
        pay(user, 999, NOW - timedelta(hours=1), status=PaymentStatus.FAILED)
        pay(user, 999, NOW - timedelta(days=1))  # veille : hors rapport
        pay(user, 1000, NOW - timedelta(days=7, hours=1))  # J-7 : comparaison
        refunded = pay(user, 999, NOW - timedelta(hours=5), status=PaymentStatus.REFUNDED)
        Refund.objects.create(payment=refunded, amount_cents=999, reason="double", created_by=user)
        Refund.objects.filter(payment=refunded).update(created_at=NOW - timedelta(hours=4))
        Subscription.objects.create(
            user=user,
            plan=Plan.objects.get(code="plus_monthly"),
            channel=Channel.GOOGLE_PLAY,
            status=SubscriptionStatus.ACTIVE,
            current_period_start=NOW - timedelta(days=1),
            current_period_end=NOW + timedelta(days=29),
            external_id="s-1",
        )

        report = finance.build_report(NOW)

        assert report.collected == {"USD": 999 + 2000 + 999, "EUR": 500}
        assert report.collected_week_ago == {"USD": 1000}
        assert report.collected_by_channel[Channel.WEB] == {"USD": 2000}
        assert report.failed_count == 1
        assert report.refunded == {"USD": 999}
        assert report.paying == 1
        assert report.mrr == {"USD": Plan.objects.get(code="plus_monthly").price_cents}

    def test_rendering(self) -> None:
        report = finance.FinanceReport(day=NOW.date(), collected={"USD": 123456}, collected_week_ago={"USD": 100000})
        text = finance.render_report(report)
        assert "Rapport financier · 19/12/2026" in text
        assert "1 234,56 USD" in text
        assert "▲ 23 %" in text

    def test_task_sends_once_per_day(self, telegram: list[dict[str, Any]]) -> None:
        daily_finance_report()
        daily_finance_report()
        assert len(telegram) == 1
        assert AdminAlert.objects.get().category == AlertCategory.FINANCE
