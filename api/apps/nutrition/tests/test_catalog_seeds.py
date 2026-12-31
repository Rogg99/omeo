"""Catalogue de référence : import_foods (profils wafct2019, fctcb2023), import_dishes et seeds versionnés."""

from __future__ import annotations

import csv
from decimal import Decimal
from io import StringIO
from pathlib import Path

import pytest
from django.conf import settings
from django.core.management import call_command

from apps.core.models import ContentStatus
from apps.nutrition import services as nutrition
from apps.nutrition.management.commands.import_dishes import parse_file
from apps.nutrition.management.commands.import_foods import aliases_from
from apps.nutrition.models import Dish, DishComponent, Food, FoodCategory

pytestmark = pytest.mark.django_db

CATALOG = Path(settings.BASE_DIR) / "seeds" / "catalog"
FOODS = CATALOG / "foods"
DISH_FILES = sorted((CATALOG / "dishes").glob("[A-Z][A-Z].yaml"))


def seed_refs() -> set[str]:
    refs = set()
    for path in FOODS.glob("*.csv"):
        with path.open(encoding="utf-8") as handle:
            refs |= {f"{path.stem}:{row['Code']}" for row in csv.DictReader(handle)}
    return refs


class TestAliases:
    def test_splits_dedupes_and_drops_the_main_name(self) -> None:
        raw = "likoké (Cichlidés)/Tilapia ; makoke, fumé/Likoké (Cichlidés)/Tilapia fumé"
        assert aliases_from(raw, exclude="Tilapia fumé") == ["likoké (Cichlidés)", "Tilapia", "makoke, fumé"]

    def test_empty(self) -> None:
        assert aliases_from(None, exclude="x") == []
        assert aliases_from(" / ; ", exclude="x") == []


class TestImportFoodsFctcb:
    def test_profile_maps_columns_category_aliases_and_salt(self, tmp_path: Path) -> None:
        path = tmp_path / "f.csv"
        path.write_text(
            "Code,Nom du produit en Français,Nom local,Food name in English,Group,ENERC(kcal),PROCNT(g),FAT(g),"
            "CHOAVLDF(g),FIBTG(g),NA(mg),FASAT(g),SUGAR(g)\n"
            '30090,"Manioc, feuilles, fraîches, crues",Nkwem/Kwemp/kwem,"Cassava, leaves",03,93,6.1,[1.5],10.4,'
            "4.0,12,,\n",
            encoding="utf-8",
        )
        call_command("import_foods", str(path), "--source", "fctcb2023", "--publish", stdout=StringIO())
        food = Food.objects.get(source="fctcb2023", source_ref="30090")
        assert food.status == ContentStatus.PUBLISHED
        assert food.category == FoodCategory.VEGETABLES
        assert food.aliases == ["Nkwem", "Kwemp", "kwem"]
        assert (food.kcal, food.fat_g, food.salt_g, food.sugars_g) == (
            Decimal(93),
            Decimal("1.5"),
            Decimal("0.03"),  # 12 mg de sodium × 2,5
            Decimal(0),
        )

    def test_reimport_keeps_admin_names_and_aliases(self, tmp_path: Path) -> None:
        path = tmp_path / "f.csv"
        header = "Code,Nom du produit en Français,Nom local,Food name in English,Group,ENERC(kcal),NA(mg)\n"
        path.write_text(header + "4009,Vernonie,Ole,Bitter leaf,04,69,5\n", encoding="utf-8")
        call_command("import_foods", str(path), "--source", "fctcb2023", stdout=StringIO())
        Food.objects.filter(source_ref="4009").update(name={"fr": "Ndolè (feuilles)"}, aliases=["ndole"])
        path.write_text(header + "4009,Vernonie,Ole,Bitter leaf,04,70,5\n", encoding="utf-8")
        call_command("import_foods", str(path), "--source", "fctcb2023", stdout=StringIO())
        food = Food.objects.get(source_ref="4009")
        # Les noms de l'admin restent ; ceux de la source, ajoutés depuis, s'y ajoutent.
        assert (food.name["fr"], food.aliases, food.kcal, food.status) == (
            "Ndolè (feuilles)",
            ["ndole", "Ole"],
            70,
            ContentStatus.DRAFT,
        )


class TestSeedFiles:
    def test_food_codes_are_unique(self) -> None:
        for path in FOODS.glob("*.csv"):
            with path.open(encoding="utf-8") as handle:
                codes = [row["Code"] for row in csv.DictReader(handle)]
            assert len(codes) == len(set(codes)), path.name

    @pytest.mark.parametrize("path", DISH_FILES, ids=lambda p: p.stem)
    def test_dish_file_is_valid_and_references_seeded_foods(self, path: Path) -> None:
        country, rows = parse_file(path)
        assert country == path.stem
        assert rows
        missing = {ref for row in rows for ref in row.components} - seed_refs()
        assert not missing


class TestRefreshDish:
    def test_per_100g_is_relative_to_the_served_portion(self) -> None:
        food = Food.objects.create(name={"fr": "Plantain"}, kcal=Decimal(150), status=ContentStatus.PUBLISHED)
        dish = Dish.objects.create(
            name={"fr": "Plantain frit"}, country="CM", standard_portion_g=50, status="published"
        )
        DishComponent.objects.create(dish=dish, food=food, grams=100)  # 100 g crus → 50 g servis (perte à la friture)
        nutrition.refresh_dish(dish=dish)
        assert dish.nutrients_per_100g["kcal"] == pytest.approx(300)

    def test_without_portion_falls_back_to_the_sum_of_components(self) -> None:
        food = Food.objects.create(name={"fr": "Riz"}, kcal=Decimal(120), status=ContentStatus.PUBLISHED)
        dish = Dish.objects.create(name={"fr": "Riz"}, country="CM", standard_portion_g=0, status="published")
        DishComponent.objects.create(dish=dish, food=food, grams=200)
        nutrition.refresh_dish(dish=dish)
        assert dish.nutrients_per_100g["kcal"] == pytest.approx(120)


class TestFullImport:
    def test_seed_catalog_publishes_everything_once(self) -> None:
        out = StringIO()
        call_command("seed_catalog", stdout=out)
        expected = sum(len(parse_file(p)[1]) for p in DISH_FILES)
        assert Dish.objects.filter(status=ContentStatus.PUBLISHED).count() == expected
        assert not Food.objects.exclude(status=ContentStatus.PUBLISHED).exists()
        # Contrôle externe : Koki mesuré à 135,2 kcal/100 g (Ponka et al., 2016).
        koki = Dish.objects.get(country="CM", name__fr="Koki")
        assert 120 <= koki.nutrients_per_100g["kcal"] <= 150
        # Ordres de grandeur des recettes types des autres régions.
        for country, name, low, high in (
            ("SN", "Thiéboudienne", 150, 230),
            ("MA", "Couscous aux sept légumes", 90, 200),
        ):
            dish = Dish.objects.get(country=country, name__fr=name)
            assert low <= dish.nutrients_per_100g["kcal"] <= high, (name, dish.nutrients_per_100g["kcal"])
        # Seeds inchangés : le démarrage suivant ne refait rien ; forcé, il ne crée rien de plus.
        call_command("seed_catalog", stdout=out)
        assert out.getvalue().rstrip().endswith("Catalogue à jour.")
        call_command("seed_catalog", "--force", stdout=StringIO())
        assert Dish.objects.count() == expected


class TestGenericLabelsMatchBaseFoods:
    """Les libellés courts de l'analyse photo doivent tomber sur l'aliment de base, pas sur une variante."""

    @pytest.mark.parametrize(
        ("label", "ref"),
        [
            ("huile de cuisson", "11_003"),
            ("oignon", "04_018|40062"),
            ("poulet", "07_030"),
            ("tomate", "04_021"),
            ("poisson fumé", "120041"),
            ("morceaux de poisson", "120040"),
            ("sauce aux arachides", "06_026"),
        ],
    )
    def test_label(self, label: str, ref: str) -> None:
        for source in ("wafct2019", "fctcb2023"):
            call_command(
                "import_foods", str(FOODS / f"{source}.csv"), "--source", source, "--publish", stdout=StringIO()
            )
        food = nutrition.match_food(label=label)
        assert food is not None, label
        assert food.source_ref in ref.split("|"), (label, food.name)


class TestDishNamesWithoutCountry:
    def test_renames_imported_names_only(self) -> None:
        from importlib import import_module

        from django.apps import apps as django_apps

        migration = import_module("apps.nutrition.migrations.0002_dish_names_without_country")
        imported = Dish.objects.create(
            name={"fr": "Riz au gras congolais", "en": "Riz au gras Congolese"},
            aliases=["riz gras"],
            country="CG",
            standard_portion_g=350,
            status=ContentStatus.PUBLISHED,
        )
        edited = Dish.objects.create(
            name={"fr": "Couscous du chef"}, country="DZ", standard_portion_g=400, status=ContentStatus.PUBLISHED
        )
        migration.rename(django_apps, None)
        imported.refresh_from_db()
        edited.refresh_from_db()
        english = next(e for c, o, _, e in migration.RENAMES if (c, o) == ("CG", "Riz au gras congolais"))
        assert imported.name == {"fr": "Riz au gras", "en": english}
        assert sorted(imported.aliases) == ["Riz au gras congolais", "riz gras"]
        assert "riz au gras congolais" in imported.search_text
        assert edited.name == {"fr": "Couscous du chef"}
        assert nutrition.match_dish(label="riz au gras congolais", country="CG") == imported
