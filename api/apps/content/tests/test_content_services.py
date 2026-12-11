"""Content (services) : favoris, contenus non publiés, rapport hebdomadaire et état des conseils."""

from __future__ import annotations

import uuid
from datetime import timedelta
from decimal import Decimal
from typing import Any

import pytest

from apps.accounts.models import User
from apps.content import services
from apps.content.models import FavoritePlant, FavoriteRecipe, Plant, PreventionTip, Recipe, UserTip
from apps.core.errors import NotFound
from apps.core.localtime import local_today
from apps.nutrition.models import DailySummary

pytestmark = pytest.mark.django_db


class TestFavorites:
    def test_recipe_and_plant_toggle(self, user: User) -> None:
        recipe = Recipe.objects.create(name={"fr": "Ndolé"}, servings=2, status="published")
        plant = Plant.objects.create(common_name={"fr": "Moringa"}, scientific_name="M. oleifera", status="published")
        services.favorite_recipe(user=user, recipe_id=recipe.pk, favorite=True)
        services.favorite_recipe(user=user, recipe_id=recipe.pk, favorite=True)
        services.favorite_plant(user=user, plant_id=plant.pk, favorite=True)
        assert FavoriteRecipe.objects.filter(user=user).count() == 1
        assert FavoritePlant.objects.filter(user=user).count() == 1
        services.favorite_recipe(user=user, recipe_id=recipe.pk, favorite=False)
        services.favorite_plant(user=user, plant_id=plant.pk, favorite=False)
        assert not FavoriteRecipe.objects.filter(user=user).exists()
        assert not FavoritePlant.objects.filter(user=user).exists()

    def test_unpublished_is_404(self, user: User) -> None:
        draft = Recipe.objects.create(name={"fr": "Brouillon"}, servings=1, status="draft")
        with pytest.raises(NotFound):
            services.favorite_recipe(user=user, recipe_id=draft.pk, favorite=True)
        with pytest.raises(NotFound):
            services.favorite_plant(user=user, plant_id=uuid.uuid4(), favorite=True)


class TestWeeklyReportAndTips:
    def test_weekly_report_is_idempotent(self, user: User) -> None:
        week_start = local_today(user) - timedelta(days=7)
        DailySummary.objects.create(user=user, date=week_start, salt_g=Decimal(6), meals_count=3)
        first = services.generate_weekly_report(user=user, week_start=week_start)
        second = services.generate_weekly_report(user=user, week_start=week_start)
        assert first.pk == second.pk
        assert isinstance(second.data, dict)

    def test_update_tip_read_and_restore(self, user: User, make_user: Any) -> None:
        tip = PreventionTip.objects.create(
            code="water", topic="water", title={"fr": "Eau"}, body={"fr": "Bois"}, trigger={}, status="published"
        )
        user_tip = UserTip.objects.create(user=user, tip=tip, triggered_on=local_today(user))
        services.update_user_tip(user=user, tip_id=user_tip.pk, read=True, dismissed=True)
        user_tip.refresh_from_db()
        assert user_tip.read_at is not None
        assert user_tip.dismissed_at is not None
        services.update_user_tip(user=user, tip_id=user_tip.pk, read=False, dismissed=False)
        user_tip.refresh_from_db()
        assert user_tip.read_at is None
        assert user_tip.dismissed_at is None
        with pytest.raises(NotFound):
            services.update_user_tip(user=user, tip_id=uuid.uuid4(), read=True, dismissed=None)
