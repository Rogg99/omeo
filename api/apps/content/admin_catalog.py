"""
Registre des types de contenus gérés dans l'admin (`/admin/content/{type}`).

Chaque type déclare : son modèle, son champ titre, ses champs traduits (couverture des langues), la validation de
`data`, la lecture (`to_data`), l'écriture (y compris les structures imbriquées) et les valeurs calculées.
Les types sans workflow éditorial (niveaux, barème, villes) sont considérés comme publiés.
"""

from __future__ import annotations

import re
from collections.abc import Callable
from dataclasses import dataclass
from decimal import Decimal
from typing import Any

from django.db import models
from django.utils import timezone
from rest_framework import serializers

from apps.accounts.models import LEGAL_TITLES, City, LegalDocument
from apps.activity.models import Exercise, Workout, WorkoutStep
from apps.blog.models import Article, Pillar, Quote, Source
from apps.blog.tasks import schedule_indexnow
from apps.content.models import FaqItem, Plant, PreventionTip, Recipe, RecipeIngredient, RecipeStep
from apps.content.services import refresh_recipe_nutrients
from apps.core.errors import ValidationFailed
from apps.core.i18n import LOCALES, validate_i18n_text
from apps.gamification.models import Badge, Level, PointRule
from apps.meals.models import Upload, UploadKind
from apps.nutrition import services as nutrition
from apps.nutrition.models import Dish, DishComponent, Food
from apps.programs.models import Challenge, Program, ProgramDay, ProgramTask, Rule

I18N = {"validators": [validate_i18n_text]}


def i18n(required: bool = True) -> serializers.JSONField:
    return serializers.JSONField(required=required, **I18N)  # type: ignore[arg-type]


@dataclass(frozen=True)
class ContentType:
    name: str
    model: type[models.Model]
    title_field: str
    i18n_fields: tuple[str, ...]
    serializer: type[serializers.Serializer[Any]]
    flat_fields: tuple[str, ...]
    write_nested: Callable[[Any, dict[str, Any]], None] = lambda obj, data: None
    read_nested: Callable[[Any], dict[str, Any]] = lambda obj: {}
    computed: Callable[[Any], dict[str, Any]] = lambda obj: {}
    has_status: bool = True
    prepare: Callable[[Any, dict[str, Any]], None] = lambda obj, data: None
    # champ du payload (`image_upload_id`) → champ du modèle recevant la clé du média (`image_key`)
    media: tuple[tuple[str, str], ...] = ()
    after_save: Callable[[Any], None] = lambda obj: None
    # Contrôles propres à la publication (lève ValidationFailed), avant la demande à quatre yeux et à l'application
    check_publish: Callable[[Any], None] = lambda obj: None
    # Champs posés au passage à `published` (date de parution…) : renvoie les champs à enregistrer en plus
    on_publish: Callable[[Any], list[str]] = lambda obj: []

    def status_of(self, obj: Any) -> str:
        if isinstance(obj, LegalDocument):
            return "published" if obj.published_at else "draft"
        return str(obj.status) if self.has_status else "published"

    def to_data(self, obj: Any) -> dict[str, Any]:
        data = {name: _plain(getattr(obj, name)) for name in self.flat_fields}
        data.update(self.read_nested(obj))
        return data

    def write(self, obj: Any, data: dict[str, Any]) -> Any:
        for name in self.flat_fields:
            if name in data:
                setattr(obj, name, data[name])
        self.prepare(obj, data)
        attach_media(obj, data, self.media)
        obj.save()
        self.write_nested(obj, data)
        self.after_save(obj)
        return obj

    def missing_locales(self, obj: Any) -> list[str]:
        title = getattr(obj, self.title_field, None)
        if not isinstance(title, dict):
            return []
        return [locale for locale in LOCALES if not title.get(locale)]


def _media_key(upload_id: Any) -> str:
    upload = Upload.objects.filter(pk=upload_id, kind=UploadKind.MEDIA).only("storage_key").first()
    if upload is None:
        raise ValidationFailed(errors={"upload_id": [{"code": "not_found", "message": str(upload_id)}]})
    return upload.storage_key


def attach_media(obj: Any, data: dict[str, Any], media: tuple[tuple[str, str], ...]) -> None:
    """Rattache les médias téléversés (bucket public) : la clé de stockage est copiée dans le contenu."""
    for payload_field, model_field in media:
        if payload_field not in data:
            continue
        value = data[payload_field]
        if model_field == "subtitles":
            obj.subtitles = {locale: _media_key(upload_id) for locale, upload_id in (value or {}).items()}
        elif model_field == "image":
            obj.image = Upload.objects.filter(pk=value, kind=UploadKind.MEDIA).first() if value else None
        else:
            setattr(obj, model_field, _media_key(value) if value else "")


def _plain(value: Any) -> Any:
    if isinstance(value, Decimal):
        return float(value)
    return value


# ───────────────────────── Sérialiseurs ─────────────────────────


class FoodData(serializers.Serializer[Any]):
    name = i18n()
    aliases = serializers.ListField(child=serializers.CharField(max_length=80), required=False, default=list)
    category = serializers.CharField(max_length=12)
    kcal = serializers.DecimalField(max_digits=6, decimal_places=2, min_value=0, max_value=900)
    protein_g = serializers.DecimalField(max_digits=6, decimal_places=2, min_value=0, max_value=100)
    carbs_g = serializers.DecimalField(max_digits=6, decimal_places=2, min_value=0, max_value=100)
    sugars_g = serializers.DecimalField(max_digits=6, decimal_places=2, min_value=0, max_value=100, required=False)
    fat_g = serializers.DecimalField(max_digits=6, decimal_places=2, min_value=0, max_value=100)
    saturated_fat_g = serializers.DecimalField(
        max_digits=6, decimal_places=2, min_value=0, max_value=100, required=False
    )
    fiber_g = serializers.DecimalField(max_digits=6, decimal_places=2, min_value=0, max_value=100, required=False)
    salt_g = serializers.DecimalField(max_digits=6, decimal_places=2, min_value=0, max_value=100, required=False)
    default_portion_g = serializers.DecimalField(max_digits=6, decimal_places=1, required=False, allow_null=True)
    source = serializers.CharField(max_length=40, required=False, allow_blank=True)  # type: ignore[assignment]


class ItemData(serializers.Serializer[Any]):
    food_id = serializers.UUIDField()
    grams = serializers.DecimalField(max_digits=6, decimal_places=1, min_value=Decimal("0.1"))


class DishData(serializers.Serializer[Any]):
    image_upload_id = serializers.UUIDField(required=False, allow_null=True)
    recipe_id = serializers.UUIDField(required=False, allow_null=True)
    name = i18n()
    aliases = serializers.ListField(child=serializers.CharField(max_length=80), required=False, default=list)
    country = serializers.CharField(max_length=2)
    standard_portion_g = serializers.DecimalField(max_digits=6, decimal_places=1)
    components = ItemData(many=True)


class RecipeIngredientData(serializers.Serializer[Any]):
    food_id = serializers.UUIDField()
    grams = serializers.DecimalField(max_digits=6, decimal_places=1)
    display = i18n(required=False)


class RecipeStepData(serializers.Serializer[Any]):
    text = i18n()


class RecipeData(serializers.Serializer[Any]):
    image_upload_id = serializers.UUIDField(required=False, allow_null=True)
    name = i18n()
    description = i18n(required=False)
    country = serializers.CharField(max_length=2, required=False, allow_blank=True)
    prep_minutes = serializers.IntegerField(min_value=0, required=False)
    cook_minutes = serializers.IntegerField(min_value=0, required=False)
    difficulty = serializers.ChoiceField(choices=["easy", "medium", "hard"], required=False)
    servings = serializers.IntegerField(min_value=1)
    tags = serializers.ListField(child=serializers.CharField(max_length=30), required=False)
    goals = serializers.ListField(child=serializers.CharField(max_length=24), required=False)
    is_free = serializers.BooleanField(required=False)
    ingredients = RecipeIngredientData(many=True)
    steps = RecipeStepData(many=True)


class PlantData(serializers.Serializer[Any]):
    image_upload_id = serializers.UUIDField(required=False, allow_null=True)
    common_name = i18n()
    scientific_name = serializers.CharField(max_length=120)
    tags = serializers.ListField(child=serializers.CharField(max_length=30), required=False)
    traditional_use = i18n()
    nutritional_benefits = i18n()
    precautions = i18n()
    contraindications = serializers.ListField(child=serializers.CharField(max_length=40), required=False)
    related_recipe_ids = serializers.ListField(child=serializers.UUIDField(), required=False)


class ExerciseData(serializers.Serializer[Any]):
    video_upload_id = serializers.UUIDField(required=False, allow_null=True)
    thumbnail_upload_id = serializers.UUIDField(required=False, allow_null=True)
    download_upload_id = serializers.UUIDField(required=False, allow_null=True)
    subtitle_upload_ids = serializers.DictField(child=serializers.UUIDField(), required=False)
    name = i18n()
    instructions = i18n()
    muscles = serializers.ListField(child=serializers.CharField(max_length=30), required=False)
    level = serializers.ChoiceField(choices=["beginner", "intermediate", "advanced"])
    equipment = serializers.ListField(child=serializers.CharField(max_length=30), required=False)
    met = serializers.DecimalField(max_digits=4, decimal_places=1, min_value=1, max_value=20)
    is_free = serializers.BooleanField(required=False)


class WorkoutStepData(serializers.Serializer[Any]):
    exercise_id = serializers.UUIDField()
    mode = serializers.ChoiceField(choices=["time", "reps"])
    duration_s = serializers.IntegerField(min_value=1, required=False, allow_null=True)
    reps = serializers.IntegerField(min_value=1, required=False, allow_null=True)
    rest_s = serializers.IntegerField(min_value=0)


class WorkoutData(serializers.Serializer[Any]):
    cover_upload_id = serializers.UUIDField(required=False, allow_null=True)
    name = i18n()
    description = i18n(required=False)
    goal = serializers.ChoiceField(choices=["cardio", "strength", "mobility"])
    level = serializers.ChoiceField(choices=["beginner", "intermediate", "advanced"])
    is_free = serializers.BooleanField(required=False)
    steps = WorkoutStepData(many=True, min_length=1)  # type: ignore[call-arg]


class RuleData(serializers.Serializer[Any]):
    metric = serializers.ChoiceField(
        choices=[
            "water_ml",
            "steps",
            "active_minutes",
            "meals_count",
            "protein_g",
            "kcal_within_target",
            "workout_completed",
            "weight_logged",
            "manual",
        ]
    )
    operator = serializers.ChoiceField(choices=["gte", "lte"])
    threshold = serializers.DecimalField(max_digits=8, decimal_places=2)


class ProgramTaskData(serializers.Serializer[Any]):
    label = i18n()  # type: ignore[assignment]
    rule = RuleData(required=False, allow_null=True)


class ProgramDayData(serializers.Serializer[Any]):
    day_index = serializers.IntegerField(min_value=1)
    tip = i18n(required=False)
    workout_id = serializers.UUIDField(required=False, allow_null=True)
    recipe_ids = serializers.ListField(child=serializers.UUIDField(), required=False, default=list)
    tasks = ProgramTaskData(many=True, required=False, default=list)


class ProgramData(serializers.Serializer[Any]):
    cover_upload_id = serializers.UUIDField(required=False, allow_null=True)
    name = i18n()
    description = i18n(required=False)
    goal = serializers.CharField(max_length=24)
    weeks = serializers.IntegerField(min_value=1, max_value=52)
    points = serializers.IntegerField(min_value=0, required=False)
    badge_id = serializers.UUIDField(required=False, allow_null=True)
    days = ProgramDayData(many=True)


class ChallengeData(serializers.Serializer[Any]):
    cover_upload_id = serializers.UUIDField(required=False, allow_null=True)
    name = i18n()
    description = i18n(required=False)
    duration_days = serializers.IntegerField(min_value=7, max_value=30)
    rule = RuleData()
    success_threshold = serializers.DecimalField(
        max_digits=3, decimal_places=2, min_value=Decimal("0.5"), max_value=1, required=False
    )
    points_per_day = serializers.IntegerField(min_value=0, required=False)
    points_completion = serializers.IntegerField(min_value=0, required=False)
    badge_id = serializers.UUIDField(required=False, allow_null=True)


class BadgeData(serializers.Serializer[Any]):
    icon_upload_id = serializers.UUIDField(required=False, allow_null=True)
    code = serializers.RegexField(r"^[a-z0-9_]+$")
    family = serializers.ChoiceField(
        choices=["streak", "nutrition", "hydration", "activity", "challenge", "program", "discovery", "referral"]
    )
    name = i18n()
    description = i18n(required=False)
    condition = serializers.DictField()
    bonus_points = serializers.IntegerField(min_value=0, required=False)


class LevelData(serializers.Serializer[Any]):
    icon_upload_id = serializers.UUIDField(required=False, allow_null=True)
    rank = serializers.IntegerField(min_value=1)
    name = i18n()
    min_points = serializers.IntegerField(min_value=0)


class PointRuleData(serializers.Serializer[Any]):
    action = serializers.CharField(max_length=30)
    points = serializers.IntegerField(min_value=0)
    cap = serializers.IntegerField(min_value=1, required=False, allow_null=True)
    cap_period = serializers.ChoiceField(choices=["day", "week", "none"], required=False)


class TipData(serializers.Serializer[Any]):
    code = serializers.CharField(max_length=40)
    topic = serializers.ChoiceField(choices=["water", "salt", "sugar", "fiber", "activity", "protein"])
    title = i18n()
    body = i18n()
    trigger = serializers.DictField()
    tier = serializers.ChoiceField(choices=["free", "plus"])
    related_recipe_ids = serializers.ListField(child=serializers.UUIDField(), required=False)
    related_plant_ids = serializers.ListField(child=serializers.UUIDField(), required=False)


class FaqData(serializers.Serializer[Any]):
    category = serializers.CharField(max_length=80)
    question = i18n()
    answer = i18n()
    order = serializers.IntegerField(min_value=0, required=False)
    audience = serializers.ChoiceField(choices=["app", "web", "both"], required=False)


class LegalData(serializers.Serializer[Any]):
    kind = serializers.ChoiceField(choices=["terms", "privacy", "cookies", "legal_notice"])
    body = i18n()
    requires_reaccept = serializers.BooleanField(required=False)


class CityData(serializers.Serializer[Any]):
    name = i18n()
    country = serializers.CharField(min_length=2, max_length=2)
    timezone = serializers.CharField(max_length=64)
    is_suggested = serializers.BooleanField(required=False)


# ───────────────────────── Structures imbriquées ─────────────────────────


def _dish_write(dish: Dish, data: dict[str, Any]) -> None:
    if "components" not in data:
        return
    dish.components.all().delete()
    foods = {str(f.pk): f for f in Food.objects.filter(pk__in=[c["food_id"] for c in data["components"]])}
    DishComponent.objects.bulk_create(
        DishComponent(dish=dish, food=foods[str(c["food_id"])], grams=c["grams"])
        for c in data["components"]
        if str(c["food_id"]) in foods
    )


def _recipe_write(recipe: Recipe, data: dict[str, Any]) -> None:
    if "ingredients" in data:
        recipe.ingredients.all().delete()
        foods = {str(f.pk): f for f in Food.objects.filter(pk__in=[i["food_id"] for i in data["ingredients"]])}
        RecipeIngredient.objects.bulk_create(
            RecipeIngredient(
                recipe=recipe,
                food=foods.get(str(i["food_id"])),
                grams=i["grams"],
                display=i.get("display") or {},
                order=index,
            )
            for index, i in enumerate(data["ingredients"], start=1)
        )
    if "steps" in data:
        recipe.steps.all().delete()
        RecipeStep.objects.bulk_create(
            RecipeStep(recipe=recipe, order=index, text=step["text"])
            for index, step in enumerate(data["steps"], start=1)
        )
    refresh_recipe_nutrients(recipe=recipe)


def _workout_write(workout: Workout, data: dict[str, Any]) -> None:
    if "steps" not in data:
        return
    workout.steps.all().delete()
    exercises = {str(e.pk): e for e in Exercise.objects.filter(pk__in=[s["exercise_id"] for s in data["steps"]])}
    steps = [
        WorkoutStep(
            workout=workout,
            order=index,
            exercise=exercises[str(s["exercise_id"])],
            mode=s["mode"],
            duration_s=s.get("duration_s"),
            reps=s.get("reps"),
            rest_s=s["rest_s"],
        )
        for index, s in enumerate(data["steps"], start=1)
        if str(s["exercise_id"]) in exercises
    ]
    WorkoutStep.objects.bulk_create(steps)
    workout.duration_s = sum((s.duration_s or (s.reps or 0) * 3) + s.rest_s for s in steps)
    workout.save(update_fields=["duration_s", "updated_at"])


def _rule(data: dict[str, Any] | None) -> Rule | None:
    return Rule.objects.create(**data) if data else None


def _program_write(program: Program, data: dict[str, Any]) -> None:
    if "badge_id" in data:
        program.badge_id = data["badge_id"]
        program.save(update_fields=["badge", "updated_at"])
    if "days" not in data:
        return
    program.days.all().delete()
    for day_data in data["days"]:
        day = ProgramDay.objects.create(
            program=program,
            day_index=day_data["day_index"],
            tip=day_data.get("tip") or {},
            workout_id=day_data.get("workout_id"),
        )
        day.suggested_recipes.set(day_data.get("recipe_ids", []))
        for order, task in enumerate(day_data.get("tasks", [])):
            ProgramTask.objects.create(day=day, label=task["label"], rule=_rule(task.get("rule")), order=order)


def _challenge_write(challenge: Challenge, data: dict[str, Any]) -> None:
    changed = []
    if "rule" in data:
        challenge.rule = _rule(data["rule"])  # type: ignore[assignment]
        changed.append("rule")
    if "badge_id" in data:
        challenge.badge_id = data["badge_id"]
        changed.append("badge")
    if changed:
        challenge.save(update_fields=[*changed, "updated_at"])


def _plant_write(plant: Plant, data: dict[str, Any]) -> None:
    if "related_recipe_ids" in data:
        plant.related_recipes.set(data["related_recipe_ids"])


def _tip_write(tip: PreventionTip, data: dict[str, Any]) -> None:
    if "related_recipe_ids" in data:
        tip.related_recipes.set(data["related_recipe_ids"])
    if "related_plant_ids" in data:
        tip.related_plants.set(data["related_plant_ids"])


def _faq_prepare(item: FaqItem, data: dict[str, Any]) -> None:
    if "category" in data:
        item.category = {**(item.category or {}), "fr": data["category"]}


def _legal_prepare(document: LegalDocument, data: dict[str, Any]) -> None:
    """Un texte légal publié ne change jamais : toute modification crée une nouvelle version en brouillon."""
    if document.pk is None or document.published_at is not None:
        latest = LegalDocument.objects.filter(kind=document.kind).order_by("-version").first()
        document.pk = None
        document.id = None
        document._state.adding = True
        document.version = (latest.version if latest else 0) + 1
        document.published_at = None
        document.title = LEGAL_TITLES[document.kind]


# ───────────────────────── Blog ─────────────────────────

SLUG_RE = r"^[a-z0-9]+(?:-[a-z0-9]+)*$"


def _slugs(value: dict[str, str]) -> dict[str, str]:
    for locale, slug in value.items():
        if slug and not re.match(SLUG_RE, slug):
            raise serializers.ValidationError(f"{locale}: lowercase letters, digits and hyphens only")
    return value


class BlogQuoteData(serializers.Serializer[Any]):
    text = i18n()
    author = serializers.CharField(max_length=160)
    source_id = serializers.UUIDField()


class BlogFaqData(serializers.Serializer[Any]):
    question = i18n()
    answer = i18n()


class BlogArticleData(serializers.Serializer[Any]):
    pillar_id = serializers.UUIDField()
    slug = serializers.JSONField(validators=[validate_i18n_text, _slugs])  # type: ignore[arg-type]
    title = i18n()
    excerpt = i18n()
    body = i18n()
    key_points = serializers.DictField(
        child=serializers.ListField(child=serializers.CharField(max_length=300), max_length=8),
        required=False,
        default=dict,
    )
    faq = BlogFaqData(many=True, required=False, default=list)
    seo_title = i18n(required=False)
    seo_description = i18n(required=False)
    keyword = i18n(required=False)
    cover_alt = i18n(required=False)
    cover_upload_id = serializers.UUIDField(required=False, allow_null=True)
    author_name = serializers.CharField(max_length=120)
    reviewed_by_name = serializers.CharField(max_length=120, required=False, allow_blank=True, default="")
    source_ids = serializers.ListField(child=serializers.UUIDField(), required=False, default=list)
    quotes = BlogQuoteData(many=True, required=False, default=list)
    published_at = serializers.DateTimeField(required=False, allow_null=True)

    def validate_pillar_id(self, value: Any) -> Any:
        if not Pillar.objects.filter(pk=value).exists():
            raise serializers.ValidationError("unknown pillar")
        return value

    def validate(self, attrs: dict[str, Any]) -> dict[str, Any]:
        known = set(Source.objects.filter(pk__in=attrs.get("source_ids", [])).values_list("pk", flat=True))
        quoted = {q["source_id"] for q in attrs.get("quotes", [])}
        if missing := (set(attrs.get("source_ids", [])) | quoted) - known:
            raise serializers.ValidationError({"source_ids": [f"unknown source {sorted(map(str, missing))[0]}"]})
        if not quoted <= set(attrs.get("source_ids", [])):
            raise serializers.ValidationError({"quotes": ["a quoted source must be listed in source_ids"]})
        return attrs


class BlogPillarData(serializers.Serializer[Any]):
    slug = serializers.RegexField(SLUG_RE, max_length=40)
    name = i18n()
    description = i18n()
    color = serializers.RegexField(r"^#[0-9A-Fa-f]{6}$")
    order = serializers.IntegerField(min_value=0, required=False, default=0)


class BlogSourceData(serializers.Serializer[Any]):
    title = serializers.CharField(max_length=300)
    publisher = serializers.CharField(max_length=160)
    url = serializers.URLField(max_length=500)
    doi = serializers.CharField(max_length=120, required=False, allow_blank=True, default="")
    year = serializers.IntegerField(min_value=1800, max_value=2100, required=False, allow_null=True)


def _article_prepare(article: Article, data: dict[str, Any]) -> None:
    """Une adresse ne désigne qu'un article : refus lisible plutôt qu'une erreur d'intégrité."""
    for locale in ("fr", "en"):
        slug = (data.get("slug") or {}).get(locale)
        if slug and Article.objects.filter(**{f"slug__{locale}": slug}).exclude(pk=article.pk).exists():
            raise ValidationFailed(errors={"slug": [{"code": "taken", "message": f"{locale} slug already used"}]})


def _article_write(article: Article, data: dict[str, Any]) -> None:
    if "source_ids" in data:
        article.sources.set(data["source_ids"])
    if "quotes" in data:
        article.quotes.all().delete()
        Quote.objects.bulk_create(
            Quote(article=article, text=q["text"], author=q["author"], source_id=q["source_id"], order=i)
            for i, q in enumerate(data["quotes"])
        )


def _article_check_publish(article: Article) -> None:
    """Publiable : une source au moins, et une adresse pour chaque langue rédigée."""
    errors: dict[str, list[dict[str, str]]] = {}
    if not article.sources.exists():
        errors["source_ids"] = [{"code": "required", "message": "at least one source"}]
    written = [locale for locale, text in article.body.items() if text]
    if not written:
        errors["body"] = [{"code": "required", "message": "empty article"}]
    if missing := [locale for locale in written if not article.slug.get(locale)]:
        errors["slug"] = [{"code": "required", "message": f"slug missing for {', '.join(missing)}"}]
    if errors:
        raise ValidationFailed(errors=errors)


def _article_on_publish(article: Article) -> list[str]:
    """Sans date programmée, l'article paraît tout de suite ; IndexNow est prévenu à l'heure de parution."""
    changed: list[str] = []
    if article.published_at is None:
        article.published_at = timezone.now()
        changed = ["published_at"]
    schedule_indexnow(article)
    return changed


def _rule_out(rule: Rule | None) -> dict[str, Any] | None:
    if rule is None:
        return None
    return {"metric": rule.metric, "operator": rule.operator, "threshold": float(rule.threshold), "period": "day"}


REGISTRY: dict[str, ContentType] = {
    "foods": ContentType(
        "foods",
        Food,
        "name",
        ("name",),
        FoodData,
        (
            "name",
            "aliases",
            "category",
            "kcal",
            "protein_g",
            "carbs_g",
            "sugars_g",
            "fat_g",
            "saturated_fat_g",
            "fiber_g",
            "salt_g",
            "default_portion_g",
            "source",
        ),
        after_save=lambda food: nutrition.save_food(food=food),  # type: ignore[arg-type]
    ),
    "dishes": ContentType(
        "dishes",
        Dish,
        "name",
        ("name",),
        DishData,
        ("name", "aliases", "country", "standard_portion_g", "recipe_id"),
        write_nested=_dish_write,
        read_nested=lambda d: {
            "components": [{"food_id": c.food_id, "grams": float(c.grams)} for c in d.components.all()]
        },
        computed=lambda d: {"nutrients_per_100g": d.nutrients_per_100g},
        after_save=lambda dish: nutrition.refresh_dish(dish=dish),  # type: ignore[arg-type]
        media=(("image_upload_id", "image"),),
    ),
    "recipes": ContentType(
        "recipes",
        Recipe,
        "name",
        ("name", "description"),
        RecipeData,
        (
            "name",
            "description",
            "country",
            "prep_minutes",
            "cook_minutes",
            "difficulty",
            "servings",
            "tags",
            "goals",
            "is_free",
        ),
        write_nested=_recipe_write,
        read_nested=lambda r: {
            "ingredients": [
                {"food_id": i.food_id, "grams": float(i.grams or 0), "display": i.display} for i in r.ingredients.all()
            ],
            "steps": [{"text": s.text} for s in r.steps.all()],
        },
        computed=lambda r: {"nutrients_per_serving": r.nutrients_per_serving},
        media=(("image_upload_id", "image_key"),),
    ),
    "plants": ContentType(
        "plants",
        Plant,
        "common_name",
        ("common_name", "traditional_use", "nutritional_benefits", "precautions"),
        PlantData,
        (
            "common_name",
            "scientific_name",
            "tags",
            "traditional_use",
            "nutritional_benefits",
            "precautions",
            "contraindications",
        ),
        write_nested=_plant_write,
        read_nested=lambda p: {"related_recipe_ids": [r.pk for r in p.related_recipes.all()]},
        media=(("image_upload_id", "image_key"),),
    ),
    "exercises": ContentType(
        "exercises",
        Exercise,
        "name",
        ("name", "instructions"),
        ExerciseData,
        ("name", "instructions", "muscles", "level", "equipment", "met", "is_free"),
        media=(
            ("video_upload_id", "video_key"),
            ("thumbnail_upload_id", "thumbnail_key"),
            ("download_upload_id", "download_key"),
            ("subtitle_upload_ids", "subtitles"),
        ),
    ),
    "workouts": ContentType(
        "workouts",
        Workout,
        "name",
        ("name", "description"),
        WorkoutData,
        ("name", "description", "goal", "level", "is_free"),
        write_nested=_workout_write,
        read_nested=lambda w: {
            "steps": [
                {
                    "exercise_id": s.exercise_id,
                    "mode": s.mode,
                    "duration_s": s.duration_s,
                    "reps": s.reps,
                    "rest_s": s.rest_s,
                }
                for s in w.steps.all()
            ]
        },
        computed=lambda w: {"duration_s": w.duration_s},
        media=(("cover_upload_id", "cover_key"),),
    ),
    "programs": ContentType(
        "programs",
        Program,
        "name",
        ("name", "description"),
        ProgramData,
        ("name", "description", "goal", "weeks", "points"),
        write_nested=_program_write,
        read_nested=lambda p: {
            "badge_id": p.badge_id,
            "days": [
                {
                    "day_index": d.day_index,
                    "tip": d.tip,
                    "workout_id": d.workout_id,
                    "recipe_ids": [r.pk for r in d.suggested_recipes.all()],
                    "tasks": [{"label": t.label, "rule": _rule_out(t.rule)} for t in d.tasks.all()],
                }
                for d in p.days.all()
            ],
        },
        media=(("cover_upload_id", "cover_key"),),
    ),
    "challenges": ContentType(
        "challenges",
        Challenge,
        "name",
        ("name", "description"),
        ChallengeData,
        ("name", "description", "duration_days", "success_threshold", "points_per_day", "points_completion"),
        write_nested=_challenge_write,
        read_nested=lambda c: {"rule": _rule_out(c.rule), "badge_id": c.badge_id},
        media=(("cover_upload_id", "cover_key"),),
    ),
    "badges": ContentType(
        "badges",
        Badge,
        "name",
        ("name", "description"),
        BadgeData,
        ("code", "family", "name", "description", "condition", "bonus_points"),
        media=(("icon_upload_id", "icon_key"),),
    ),
    "levels": ContentType(
        "levels",
        Level,
        "name",
        ("name",),
        LevelData,
        ("rank", "name", "min_points"),
        has_status=False,
        media=(("icon_upload_id", "icon_key"),),
    ),
    "point-rules": ContentType(
        "point-rules",
        PointRule,
        "action",
        (),
        PointRuleData,
        ("action", "points", "cap", "cap_period"),
        has_status=False,
    ),
    "prevention-tips": ContentType(
        "prevention-tips",
        PreventionTip,
        "title",
        ("title", "body"),
        TipData,
        ("code", "topic", "title", "body", "trigger", "tier"),
        write_nested=_tip_write,
        read_nested=lambda t: {
            "related_recipe_ids": [r.pk for r in t.related_recipes.all()],
            "related_plant_ids": [p.pk for p in t.related_plants.all()],
        },
    ),
    "faq": ContentType(
        "faq",
        FaqItem,
        "question",
        ("question", "answer"),
        FaqData,
        ("question", "answer", "order", "audience"),
        prepare=_faq_prepare,
        read_nested=lambda f: {"category": f.category.get("fr", "")},
    ),
    "legal": ContentType(
        "legal",
        LegalDocument,
        "title",
        ("body",),
        LegalData,
        ("kind", "body", "requires_reaccept"),
        has_status=False,
        prepare=_legal_prepare,
    ),
    "blog-articles": ContentType(
        "blog-articles",
        Article,
        "title",
        ("title", "excerpt", "body"),
        BlogArticleData,
        (
            "pillar_id",
            "slug",
            "title",
            "excerpt",
            "body",
            "key_points",
            "faq",
            "seo_title",
            "seo_description",
            "keyword",
            "cover_alt",
            "author_name",
            "reviewed_by_name",
            "published_at",
        ),
        prepare=_article_prepare,
        write_nested=_article_write,
        read_nested=lambda a: {
            "source_ids": [s.pk for s in a.sources.all()],
            "quotes": [{"text": q.text, "author": q.author, "source_id": q.source_id} for q in a.quotes.all()],
        },
        computed=lambda a: {"likes_count": a.likes_count, "comments_count": a.comments_count},
        media=(("cover_upload_id", "cover_key"),),
        check_publish=_article_check_publish,
        on_publish=_article_on_publish,
    ),
    "blog-pillars": ContentType(
        "blog-pillars",
        Pillar,
        "name",
        ("name", "description"),
        BlogPillarData,
        ("slug", "name", "description", "color", "order"),
        has_status=False,
    ),
    "blog-sources": ContentType(
        "blog-sources",
        Source,
        "title",
        (),
        BlogSourceData,
        ("title", "publisher", "url", "doi", "year"),
        has_status=False,
    ),
    "cities": ContentType(
        "cities", City, "name", ("name",), CityData, ("name", "country", "timezone", "is_suggested"), has_status=False
    ),
}


def get(type_name: str) -> ContentType:
    content_type = REGISTRY.get(type_name)
    if content_type is None:
        raise KeyError(type_name)
    return content_type
