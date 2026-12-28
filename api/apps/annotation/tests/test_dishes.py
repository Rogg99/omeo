"""App d'annotation, lot 2 : plats du jour et de la semaine (F1, F2), détail d'un plat (F3)."""

from __future__ import annotations

from collections.abc import Callable
from datetime import date, datetime, timedelta
from typing import Any
from zoneinfo import ZoneInfo

import pytest
from rest_framework.test import APIClient

from apps.accounts.models import User
from apps.annotation import stats
from apps.annotation.models import AnnotationItem, ItemStatus
from apps.foodscan.models import ScanReview
from apps.meals.models import Analysis

pytestmark = pytest.mark.django_db
DISHES = "/api/v1/annotation/dishes"
Annotate = Callable[..., tuple[User, APIClient]]


def review(client: APIClient, item: AnnotationItem, verdict: str, **extra: Any) -> None:
    url = f"/api/v1/annotation/analyses/{item.analysis_id}/review"
    response = client.put(url, {"verdict": verdict, **extra}, format="json")
    assert response.status_code == 200, response.content


@pytest.fixture
def items(
    knowledge: None, make_scanner: Callable[..., User], make_analysis: Callable[..., Analysis]
) -> list[AnnotationItem]:
    scanner = make_scanner()
    for label in ("Ndolé", "Ndolé", "Soya"):
        make_analysis(scanner, label=label)
    return list(AnnotationItem.objects.order_by("created_at"))


def age(days: int) -> None:
    """Recule tous les avis existants de `days` jours."""
    for row in ScanReview.objects.all():
        ScanReview.objects.filter(pk=row.pk).update(created_at=row.created_at - timedelta(days=days))


class TestWindow:
    def test_day_starts_at_local_midnight(self) -> None:
        tz = ZoneInfo("Africa/Douala")  # UTC+1
        now = datetime(2026, 12, 28, 23, 30, tzinfo=ZoneInfo("UTC"))  # 00:30 le 29 à Douala
        win = stats.window(period="day", tz=tz, now=now)
        assert win.start == datetime(2026, 12, 29, tzinfo=tz)
        assert win.days == (date(2026, 12, 29),)

    def test_week_covers_seven_days(self) -> None:
        win = stats.window(period="week", tz=ZoneInfo("UTC"), now=datetime(2026, 12, 28, 9, tzinfo=ZoneInfo("UTC")))
        assert len(win.days) == 7
        assert win.previous_start == win.start - timedelta(days=7)


class TestDishesOfTheDay:
    def test_counts_gauge_state_and_new(self, items: list[AnnotationItem], make_annotator: Annotate) -> None:
        ndole_a, ndole_b, soya = items
        for _ in range(3):
            _, client = make_annotator()
            review(client, ndole_a, "confirm")
        _, client = make_annotator()
        review(client, ndole_b, "wrong_dish", corrected_dish_key="eru")
        review(client, soya, "skip")

        _, viewer = make_annotator()
        body = viewer.get(DISHES, {"tz": "Africa/Douala"}).json()
        assert body["period"] == "day"
        assert body["confusions"] == []
        assert body["ai_accuracy_trend"] is None
        ndole, soya_row = body["items"]  # les plus discutés d'abord
        assert (ndole["key"], ndole["reviews_count"], ndole["confirmed_count"], ndole["corrected_count"]) == (
            "ndole",
            4,
            3,
            1,
        )
        assert ndole["agreement_percent"] == 75
        assert ndole["state"] == "in_progress"  # une analyse tranchée, l'autre non
        assert ndole["is_new"] is True
        assert ndole["daily"] == []
        assert ndole["thumb_url"].startswith("https://s3.test/annotation/")
        assert soya_row["agreement_percent"] is None  # seulement « je ne sais pas »
        assert body["ai_accuracy_percent"] == 75

    def test_yesterday_not_today_and_dish_no_longer_new(
        self, items: list[AnnotationItem], make_annotator: Annotate
    ) -> None:
        _, client = make_annotator()
        review(client, items[0], "confirm")
        age(2)
        _, other = make_annotator()
        review(other, items[1], "confirm")
        body = other.get(DISHES).json()
        assert [(i["key"], i["reviews_count"], i["is_new"]) for i in body["items"]] == [("ndole", 1, False)]

    def test_states(self, items: list[AnnotationItem], make_annotator: Annotate) -> None:
        ndole_a, _, soya = items
        for _ in range(3):
            _, client = make_annotator()
            review(client, soya, "confirm")
        _, client = make_annotator()
        review(client, ndole_a, "confirm")
        AnnotationItem.objects.filter(pk=ndole_a.pk).update(status=ItemStatus.DISPUTED)
        states = {i["key"]: i["state"] for i in client.get(DISHES).json()["items"]}
        assert states == {"soya": "consensus", "ndole": "disputed"}

    def test_own_photo_never_used_as_thumbnail(self, items: list[AnnotationItem], make_annotator: Annotate) -> None:
        _, client = make_annotator()
        review(client, items[2], "confirm")
        viewer, viewer_client = make_annotator()
        AnnotationItem.objects.filter(pk=items[2].pk).update(owner=viewer)
        client = viewer_client
        assert client.get(DISHES).json()["items"][0]["thumb_url"] is None

    def test_other_country_and_app_feedback_ignored(
        self, items: list[AnnotationItem], make_annotator: Annotate
    ) -> None:
        _, client = make_annotator()
        review(client, items[0], "confirm")
        ScanReview.objects.update(country="FR")
        ScanReview.objects.create(
            source=ScanReview.Source.APP,
            country="CM",
            predicted_key="ndole",
            predicted_label="Ndolé",
            verdict="confirm",
        )
        assert client.get(DISHES).json()["items"] == []

    def test_bad_params(self, make_annotator: Annotate) -> None:
        _, client = make_annotator()
        assert client.get(DISHES, {"period": "month"}).status_code == 400
        assert client.get(DISHES, {"tz": "Mars/Olympus"}).status_code == 400

    def test_non_annotator_refused(self, api: APIClient) -> None:
        assert api.get(DISHES).status_code in (401, 403)


class TestWeek:
    def test_daily_trend_and_confusions(self, items: list[AnnotationItem], make_annotator: Annotate) -> None:
        ndole_a, ndole_b, soya = items
        # Semaine précédente : l'IA avait raison une fois sur deux.
        _, early = make_annotator()
        review(early, ndole_a, "confirm")
        review(early, ndole_b, "wrong_dish", corrected_dish_key="eru")
        age(8)
        # Cette semaine : deux corrections Ndolé → Eru, un accord sur le soya, l'une des corrections il y a 2 jours.
        _, first = make_annotator()
        review(first, ndole_a, "wrong_dish", corrected_dish_key="eru")
        age(2)
        _, second = make_annotator()
        review(second, ndole_b, "wrong_dish", corrected_dish_key="eru")
        review(second, soya, "confirm")

        body = second.get(DISHES, {"period": "week"}).json()
        ndole = next(i for i in body["items"] if i["key"] == "ndole")
        assert len(ndole["daily"]) == 7
        assert ndole["daily"][-1] == 1
        assert ndole["daily"][-3] == 1
        assert ndole["is_new"] is False
        assert body["ai_accuracy_percent"] == 33  # 1 accord sur 3
        assert body["ai_accuracy_trend"] == 33 - 50
        [confusion] = body["confusions"]
        assert (confusion["predicted"]["key"], confusion["correct"]["key"], confusion["count"]) == ("ndole", "eru", 2)
        assert confusion["correct"]["thumb_url"] is None  # aucun scan prédit « Eru »


class TestDishDetail:
    def test_gallery_breakdown_and_rules(self, items: list[AnnotationItem], make_annotator: Annotate) -> None:
        ndole_a, ndole_b, _ = items
        for _ in range(3):
            _, client = make_annotator()
            review(client, ndole_a, "wrong_dish", corrected_dish_key="eru")
        _, client = make_annotator()
        review(client, ndole_b, "unusable", unusable_reason="blurry")

        body = client.get(f"{DISHES}/ndole", {"period": "week"}).json()
        assert {p["analysis_id"] for p in body["photos"]} == {str(ndole_a.analysis_id), str(ndole_b.analysis_id)}
        assert body["breakdown"] == {
            "confirmed": 0,
            "unusable": 1,
            "skipped": 0,
            "corrections": [{"key": "eru", "label": "Eru", "count": 3}],
        }
        [rule] = body["rules"]  # créée par le consensus des trois corrections
        assert (rule["correct_key"], rule["support"]) == ("eru", 3)
        assert len(body["daily"]) == 7

    def test_unknown_or_quiet_dish_404(self, items: list[AnnotationItem], make_annotator: Annotate) -> None:
        _, client = make_annotator()
        assert client.get(f"{DISHES}/ndole").status_code == 404
        assert client.get(f"{DISHES}/%20").status_code == 404

    def test_withdrawn_photos_hidden(self, items: list[AnnotationItem], make_annotator: Annotate) -> None:
        _, client = make_annotator()
        review(client, items[0], "confirm")
        AnnotationItem.objects.filter(pk=items[0].pk).update(status=ItemStatus.WITHDRAWN)
        body = client.get(f"{DISHES}/ndole").json()
        assert body["photos"] == []
        assert body["thumb_url"] is None
