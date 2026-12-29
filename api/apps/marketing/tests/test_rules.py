"""Règles pures du moteur marketing : plafonds, cycle de vie, risque, rétention, temps forts, partenaires, publicité."""

from __future__ import annotations

from datetime import UTC, date, datetime, time, timedelta

from apps.marketing import rules

NOW = datetime(2027, 3, 1, 10, tzinfo=UTC)


def facts(**overrides: object) -> rules.LifecycleFacts:
    base: dict[str, object] = {
        "hours_since_signup": 100.0,
        "meals_total": 10,
        "days_since_last_meal": 0,
        "tier": "plus",
        "trial_hours_left": None,
        "days_active": 3,
        "referrals": 0,
        "is_subscriber": False,
        "subscription_days": 0,
        "account_days": 5,
        "progress_locked_hit": False,
        "days_since_expired": None,
    }
    base.update(overrides)
    return rules.LifecycleFacts(**base)  # type: ignore[arg-type]


class TestCaps:
    def test_defaults_and_override(self) -> None:
        assert rules.cap_for("push") == (3, 7)
        assert rules.cap_for("push", {"push": [5, 7]}) == (5, 7)

    def test_may_touch(self) -> None:
        assert rules.may_touch(sent_in_window=2, limit=3)
        assert not rules.may_touch(sent_in_window=3, limit=3)

    def test_quiet_hours(self) -> None:
        assert rules.in_marketing_quiet_hours(time(21, 30))
        assert rules.in_marketing_quiet_hours(time(7, 59))
        assert not rules.in_marketing_quiet_hours(time(8, 0))


class TestLifecycle:
    def test_first_scan_nudge_after_four_hours(self) -> None:
        assert rules.lifecycle_steps(facts(meals_total=0, hours_since_signup=3)) == []
        assert rules.lifecycle_steps(facts(meals_total=0, hours_since_signup=5))[0] == "first_scan_nudge"

    def test_trial_recap_the_day_before_the_end(self) -> None:
        assert "trial_recap" in rules.lifecycle_steps(facts(tier="trial", trial_hours_left=30))
        assert "trial_recap" not in rules.lifecycle_steps(facts(tier="trial", trial_hours_left=10))

    def test_free_with_a_week_of_data_sees_progress_locked(self) -> None:
        steps = rules.lifecycle_steps(facts(tier="free", progress_locked_hit=True, days_active=7))
        assert steps[0] == "progress_locked"

    def test_inactivity_and_winback(self) -> None:
        assert "inactive_5" in rules.lifecycle_steps(facts(days_since_last_meal=6))
        assert "inactive_21" in rules.lifecycle_steps(facts(days_since_last_meal=25))
        assert "winback_30" in rules.lifecycle_steps(facts(days_since_expired=31))
        assert "winback_90" in rules.lifecycle_steps(facts(days_since_expired=90))

    def test_anniversary(self) -> None:
        assert "anniversary" in rules.lifecycle_steps(facts(account_days=365))

    def test_dedupe_keys(self) -> None:
        assert rules.lifecycle_dedupe("trial_recap", account_days=2, days_since_last_meal=0) == "lifecycle:trial_recap"
        first = rules.lifecycle_dedupe("inactive_5", account_days=40, days_since_last_meal=6)
        later = rules.lifecycle_dedupe("inactive_5", account_days=80, days_since_last_meal=6)
        assert first != later  # une nouvelle période d'inactivité peut relancer


class TestRisk:
    def test_score_and_factors(self) -> None:
        score, factors = rules.risk_score(
            rules.RiskFacts(
                meals_last_7=2,
                meals_prev_7=10,
                streak_broken_recently=True,
                quota_unused_days=4,
                scan_failures_7=0,
                open_support=False,
                days_since_last_meal=5,
                payment_failed=False,
            )
        )
        assert set(factors) == {"usage_drop", "streak_broken", "quota_unused", "inactive"}
        assert score == 80

    def test_action_for_subscribers_only(self) -> None:
        assert rules.risk_action(80, ["inactive"], is_subscriber=False) is None
        assert rules.risk_action(80, ["payment_failed"], is_subscriber=True) == "payment_update"
        assert rules.risk_action(50, ["scan_failures"], is_subscriber=True) == "scan_help"
        assert rules.risk_action(50, ["inactive"], is_subscriber=True) == "value_reminder"
        assert rules.risk_action(30, ["inactive"], is_subscriber=True) is None


class TestMemorable:
    def test_seniority(self) -> None:
        assert rules.seniority_milestone(90) == 3
        assert rules.seniority_milestone(91) is None

    def test_surprise_once_a_month_after_effort(self) -> None:
        assert not rules.surprise_eligible(last_surprise_at=None, now=NOW, effort_days=10)
        assert rules.surprise_eligible(last_surprise_at=None, now=NOW, effort_days=15)
        assert not rules.surprise_eligible(last_surprise_at=NOW - timedelta(days=10), now=NOW, effort_days=20)


class TestRetention:
    def test_offer_by_reason(self) -> None:
        offer = rules.retention_offer("too_expensive", offer_used_at=None, now=NOW, channel="web")
        assert (offer.kind, offer.percent, offer.months) == ("discount", 50, 3)
        assert rules.retention_offer("scan_wrong", offer_used_at=None, now=NOW, channel="web").days == 30
        assert rules.retention_offer("other", offer_used_at=None, now=NOW, channel="web").kind == "none"

    def test_pause_only_on_google_play(self) -> None:
        assert rules.retention_offer("not_used", offer_used_at=None, now=NOW, channel="google_play").kind == "pause"
        offer = rules.retention_offer("not_used", offer_used_at=None, now=NOW, channel="app_store")
        assert (offer.kind, offer.days) == ("free_days", 30)

    def test_once_a_year(self) -> None:
        used = NOW - timedelta(days=100)
        assert rules.retention_offer("too_expensive", offer_used_at=used, now=NOW, channel="web").kind == "none"

    def test_discount_capped_by_floor(self) -> None:
        offer = rules.retention_offer("too_expensive", offer_used_at=None, now=NOW, channel="web", floor_percent=30)
        assert offer.percent == 30

    def test_winback_and_renewal(self) -> None:
        assert rules.winback_due(days_since_expired=30, attempts=0)
        assert not rules.winback_due(days_since_expired=30, attempts=3)
        assert rules.renewal_reminder_due(days_to_renewal=7, interval="year")
        assert not rules.renewal_reminder_due(days_to_renewal=7, interval="month")


class TestMoments:
    def test_steps_due_in_order(self) -> None:
        start, end = date(2027, 5, 20), date(2027, 5, 20)
        assert rules.moment_steps_due(today=date(2027, 4, 19), starts_on=start, ends_on=end, done=[]) == []
        assert rules.moment_steps_due(today=date(2027, 4, 20), starts_on=start, ends_on=end, done=[]) == ["prepare"]
        due = rules.moment_steps_due(today=date(2027, 5, 21), starts_on=start, ends_on=end, done=["prepare"])
        assert due == ["partners", "announce", "eve", "day", "recap"]

    def test_status(self) -> None:
        start = date(2027, 5, 20)
        assert rules.moment_status(today=date(2027, 4, 1), starts_on=start, ends_on=start) == "planned"
        assert rules.moment_status(today=date(2027, 5, 1), starts_on=start, ends_on=start) == "preparing"
        assert rules.moment_status(today=date(2027, 5, 20), starts_on=start, ends_on=start) == "running"
        assert rules.moment_status(today=date(2027, 5, 30), starts_on=start, ends_on=start) == "done"

    def test_at_most_two_and_religious_opt_out(self) -> None:
        refs = [
            rules.MomentRef(code="ramadan", weight=90, religious=True),
            rules.MomentRef(code="water", weight=50, religious=False),
            rules.MomentRef(code="womens_day", weight=45, religious=False),
        ]
        assert [m.code for m in rules.moments_for_user(refs, religious_opt_out=False)] == ["ramadan", "water"]
        kept = rules.moments_for_user(refs, religious_opt_out=True)
        assert [m.code for m in kept] == ["water", "womens_day"]


class TestPartnersAndAds:
    def test_partner_score(self) -> None:
        high = rules.partner_score(kind="gym", audience_size=800, country_open=True, has_email=True, has_website=True)
        low = rules.partner_score(kind="event", audience_size=0, country_open=False, has_email=False, has_website=False)
        assert high == 90
        assert low == 15

    def test_followups_stop_after_two(self) -> None:
        assert rules.next_followup(followups_done=0, last_contact_at=NOW) == NOW + timedelta(days=5)
        assert rules.next_followup(followups_done=2, last_contact_at=NOW) is None

    def test_ad_pause(self) -> None:
        common = {"daily_budget_cents": 2000, "subscriber_value_cents": 4000}
        assert (
            rules.ad_pause_reason(
                spent_cents=10000, total_budget_cents=10000, spent_today_cents=0, installs=5, subscribers=1, **common
            )
            == "budget_exhausted"
        )
        assert (
            rules.ad_pause_reason(
                spent_cents=6000, total_budget_cents=50000, spent_today_cents=0, installs=0, subscribers=0, **common
            )
            == "no_installs"
        )
        assert (
            rules.ad_pause_reason(
                spent_cents=6000, total_budget_cents=50000, spent_today_cents=0, installs=30, subscribers=1, **common
            )
            == "cac_too_high"
        )
        assert (
            rules.ad_pause_reason(
                spent_cents=6000, total_budget_cents=50000, spent_today_cents=0, installs=30, subscribers=10, **common
            )
            is None
        )

    def test_country_open(self) -> None:
        assert not rules.country_open(scan_success_rate=None)
        assert rules.country_open(scan_success_rate=0.9)


class TestGuardrails:
    def test_medical_promises_refused(self) -> None:
        assert not rules.check_texts({"headline": "Ce plat guérit le diabète", "body": ""}).ok
        assert not rules.check_texts({"headline": "Perds 10 kg en un mois", "body": ""}).ok
        assert not rules.check_texts({"headline": "Lose 5 kg fast", "body": ""}).ok

    def test_health_topic_flagged(self) -> None:
        report = rules.check_texts({"headline": "Journée du diabète", "body": "Équilibre ton assiette."})
        assert report.ok
        assert report.health_topic

    def test_lengths_and_missing(self) -> None:
        assert "headline_missing" in rules.check_texts({"headline": " ", "body": ""}).problems
        assert "body_too_long" in rules.check_texts({"headline": "Ok", "body": "x" * 300}).problems

    def test_contrast(self) -> None:
        assert rules.contrast_ratio("#000000", "#ffffff") > 20
        assert rules.contrast_ratio("#fbf8f2", "#f6f1e7") < 1.5

    def test_policy(self) -> None:
        assert rules.level_for("lifecycle_message") == "simple"
        assert rules.level_for("partner_outreach") == "medium"
        assert rules.level_for("refund_alternative") == "critical"
        assert rules.level_for("unknown_action") == "critical"
        assert rules.level_for("series_asset", rejections=2) == "critical"
