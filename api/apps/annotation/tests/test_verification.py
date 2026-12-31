"""App d'annotation, lot 5 : le verdict revient à l'usager (F13), sans jamais modifier son repas en silence."""

from __future__ import annotations

from collections.abc import Callable
from datetime import timedelta
from typing import Any

import pytest
from django.utils import timezone
from rest_framework.test import APIClient

from apps.accounts.models import User
from apps.annotation import services as annotation
from apps.annotation.models import AnnotationItem, ItemStatus
from apps.core.models import ContentStatus
from apps.meals import services as meals
from apps.meals.models import Analysis, Meal, MealSource, ReviewStatus
from apps.notifications.models import Notification, NotificationPreference
from apps.nutrition import services as nutrition
from apps.nutrition.models import Dish, DishComponent, Food

pytestmark = pytest.mark.django_db
ERU = {"verdict": "wrong_dish", "corrected_dish_key": "eru"}

MakeAnnotator = Callable[..., tuple[User, APIClient]]


@pytest.fixture
def eru_dish() -> Dish:
    leaf = nutrition.save_food(
        food=Food(name={"fr": "Feuilles d'eru"}, kcal=60, protein_g=4, status=ContentStatus.PUBLISHED)
    )
    dish = Dish.objects.create(name={"fr": "Eru"}, country="CM", standard_portion_g=300, status="published")
    DishComponent.objects.create(dish=dish, food=leaf, grams=300)
    nutrition.refresh_dish(dish=dish)
    return dish


@pytest.fixture
def logged(
    knowledge: None, make_scanner: Callable[..., User], make_analysis: Callable[..., Analysis]
) -> Callable[..., tuple[User, Meal, AnnotationItem]]:
    """Repas photo enregistré par l'usager, son analyse dans la file des annotateurs."""

    def _make(*, corrected: str = "") -> tuple[User, Meal, AnnotationItem]:
        owner = make_scanner()
        # Le plat prédit a sa fiche, comme en production : l'analyse retient le ndolé, pas son alternative.
        if not Dish.objects.filter(name__fr="Ndolé").exists():
            leaves = nutrition.save_food(food=Food(name={"fr": "Vernonie"}, kcal=50, status=ContentStatus.PUBLISHED))
            ndole = Dish.objects.create(name={"fr": "Ndolé"}, country="CM", standard_portion_g=300, status="published")
            DishComponent.objects.create(dish=ndole, food=leaves, grams=300)
            nutrition.refresh_dish(dish=ndole)
        analysis = make_analysis(owner)
        if corrected:
            Analysis.objects.filter(pk=analysis.pk).update(corrected_dish_label=corrected)
        rice = nutrition.save_food(
            food=Food(name={"fr": "Riz"}, kcal=130, protein_g=2.7, status=ContentStatus.PUBLISHED)
        )
        meal = meals.create_meal(
            user=owner,
            source=MealSource.PHOTO,
            meal_type="lunch",
            analysis_id=analysis.pk,
            items=[{"food_id": rice.pk, "grams": 200}],
        ).meal
        return owner, meal, AnnotationItem.objects.get(analysis_id=analysis.pk)

    return _make


def vote_all(make_annotator: MakeAnnotator, item: AnnotationItem, body: dict[str, Any]) -> None:
    for _ in range(3):
        _, client = make_annotator()
        response = client.put(f"/api/v1/annotation/analyses/{item.analysis_id}/review", body, format="json")
        assert response.status_code == 200, response.content


def client_for(user: User) -> APIClient:
    client = APIClient()
    client.force_authenticate(user)
    return client


def verification(user: User, meal: Meal) -> Any:
    response = client_for(user).get(f"/api/v1/me/meals/{meal.pk}")
    assert response.status_code == 200, response.content
    return response.json()["verification"]


class TestVerdict:
    def test_pending_once_in_queue(self, logged: Callable[..., Any]) -> None:
        owner, meal, _ = logged()
        assert verification(owner, meal) == {"status": "pending", "dish": None, "apply_available": False}

    def test_other_dish_notifies_and_offers(
        self, logged: Callable[..., Any], make_annotator: MakeAnnotator, eru_dish: Dish
    ) -> None:
        owner, meal, item = logged()
        vote_all(make_annotator, item, ERU)
        notification = Notification.objects.get(user=owner, category="analysis_verified")
        assert "Eru" in notification.body
        assert verification(owner, meal) == {
            "status": "verified",
            "dish": {"key": "eru", "label": "Eru"},
            "apply_available": True,
        }
        meal.refresh_from_db()
        assert meal.title != "Eru"  # jamais appliqué sans l'usager

    def test_confirmed_correction_thanks(self, logged: Callable[..., Any], make_annotator: MakeAnnotator) -> None:
        owner, meal, item = logged(corrected="Eru")
        vote_all(make_annotator, item, ERU)
        notification = Notification.objects.get(user=owner, category="analysis_verified")
        assert notification.body == "Votre correction a été confirmée."
        assert verification(owner, meal)["apply_available"] is False

    def test_ai_right_is_silent(self, logged: Callable[..., Any], make_annotator: MakeAnnotator) -> None:
        owner, meal, item = logged()
        vote_all(make_annotator, item, {"verdict": "confirm"})
        assert not Notification.objects.filter(user=owner).exists()
        assert verification(owner, meal)["status"] == "verified"

    def test_unusable_changes_nothing(self, logged: Callable[..., Any], make_annotator: MakeAnnotator) -> None:
        owner, meal, item = logged()
        vote_all(make_annotator, item, {"verdict": "unusable", "unusable_reason": "blurry"})
        item.refresh_from_db()
        assert item.status == ItemStatus.UNUSABLE
        assert not Notification.objects.filter(user=owner).exists()
        assert verification(owner, meal) == {"status": "unusable", "dish": None, "apply_available": False}

    def test_preference_off_mutes(
        self, logged: Callable[..., Any], make_annotator: MakeAnnotator, eru_dish: Dish
    ) -> None:
        owner, _meal, item = logged()
        preference, _ = NotificationPreference.objects.get_or_create(user=owner)
        preference.categories = {**preference.categories, "meal_verifications": False}
        preference.save()
        vote_all(make_annotator, item, ERU)
        assert not Notification.objects.filter(user=owner).exists()


class TestApplyOrKeep:
    def test_apply_rebuilds_meal(
        self, logged: Callable[..., Any], make_annotator: MakeAnnotator, eru_dish: Dish
    ) -> None:
        owner, meal, item = logged()
        vote_all(make_annotator, item, ERU)
        response = client_for(owner).post(f"/api/v1/me/meals/{meal.pk}/apply-verification")
        assert response.status_code == 200, response.content
        body = response.json()["meal"]
        assert body["title"] == "Eru"
        assert [i["grams"] for i in body["items"]] == [300.0]
        assert body["verification"]["apply_available"] is False
        again = client_for(owner).post(f"/api/v1/me/meals/{meal.pk}/keep-verification")
        assert again.status_code == 409

    def test_keep_withdraws_offer(
        self, logged: Callable[..., Any], make_annotator: MakeAnnotator, eru_dish: Dish
    ) -> None:
        owner, meal, item = logged()
        vote_all(make_annotator, item, ERU)
        response = client_for(owner).post(f"/api/v1/me/meals/{meal.pk}/keep-verification")
        assert response.status_code == 200, response.content
        assert response.json()["verification"]["apply_available"] is False
        assert response.json()["title"] == meal.title

    def test_offer_expires(self, logged: Callable[..., Any], make_annotator: MakeAnnotator, eru_dish: Dish) -> None:
        owner, meal, item = logged()
        vote_all(make_annotator, item, ERU)
        Analysis.objects.filter(pk=item.analysis_id).update(verified_at=timezone.now() - timedelta(days=8))
        assert verification(owner, meal)["apply_available"] is False
        response = client_for(owner).post(f"/api/v1/me/meals/{meal.pk}/apply-verification")
        assert response.status_code == 409

    def test_other_user_cannot_apply(
        self, logged: Callable[..., Any], make_annotator: MakeAnnotator, eru_dish: Dish
    ) -> None:
        _owner, meal, item = logged()
        vote_all(make_annotator, item, ERU)
        stranger, _ = make_annotator()
        assert client_for(stranger).post(f"/api/v1/me/meals/{meal.pk}/apply-verification").status_code == 404


def test_withdrawn_consent_clears_pending(logged: Callable[..., Any]) -> None:
    owner, _meal, item = logged()
    assert Analysis.objects.get(pk=item.analysis_id).review_status == ReviewStatus.PENDING
    annotation.withdraw_user_items(user_id=owner.pk)
    assert Analysis.objects.get(pk=item.analysis_id).review_status == ""


def test_contributions_count(logged: Callable[..., Any], make_annotator: MakeAnnotator) -> None:
    owner, _meal, _item = logged()
    response = client_for(owner).get("/api/v1/me/contributions")
    assert response.status_code == 200
    assert response.json() == {"confirmed_corrections": 0}
