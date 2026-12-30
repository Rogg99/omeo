"""
Retire le gentilé des noms de plats importés (« Riz au gras congolais » → « Riz au gras ») : le pays est déjà
celui de la fiche. Mêmes noms que les seeds régénérés (docs/meals_db/enrichissement/seeds.py, strip_country).

Un plat n'est renommé que si son nom français est encore celui de l'import (jamais un nom corrigé dans l'admin)
et si le nouveau nom est libre dans son pays. L'ancien nom reste en autre nom, pour la recherche.
"""

from __future__ import annotations

from typing import Any

from django.db import migrations

from apps.nutrition.search import search_text

# (pays, ancien nom fr, nouveau nom fr, nouveau nom en)
RENAMES = (
    ('CD', 'Kitfo / Steak tartare congolais', 'Kitfo / Steak tartare', 'Kitfo / Steak tartare'),
    ('CF', 'Chikwangue centrafricaine', 'Chikwangue', 'Chikwangue'),
    ('CF', "Bongo'o centrafricain", "Bongo'o", "Bongo'o"),
    ('CF', 'Riz au gras centrafricain', 'Riz au gras', 'Rice with gras'),
    ('CG', 'Riz au gras congolais', 'Riz au gras', 'Rice with gras'),
    ('DJ', 'Spaghetti djiboutien', 'Spaghetti', 'Spaghetti'),
    ('DZ', 'Couscous algérien', 'Couscous', 'Couscous'),
    ('ER', 'Lasagna érythréenne', 'Lasagna', 'Lasagna'),
    ('ER', 'Cappuccino érythréen', 'Cappuccino', 'Cappuccino'),
    ('ET', "Pasta (spaghetti à l'éthiopienne)", 'Pasta (spaghetti)', 'Pasta (spaghetti)'),
    ('ET', 'Mandazi éthiopien', 'Mandazi', 'Mandazi'),
    ('GA', 'Kumu (Okok gabonais)', 'Kumu (Okok)', 'Kumu (Okok)'),
    ('GA', 'Folon gabonais', 'Folon', 'Folon'),
    ('GA', 'Riz au gras gabonais', 'Riz au gras', 'Rice with gras'),
    ('LY', 'Couscous libyen', 'Couscous', 'Couscous'),
    ('LY', 'Thé rouge libyen', 'Thé rouge', 'Tea rouge'),
    ('LY', 'Shakshouka libyenne', 'Shakshouka', 'Shakshouka'),
    ('MA', 'Lentilles à la marocaine', 'Lentilles', 'Lentilles'),
    ('MA', 'Salade marocaine', 'Salade', 'Salad'),
    ('MG', 'Café malgache', 'Café', 'Coffee'),
    ('ML', 'Thé malien', 'Thé', 'Tea'),
    ('MR', 'Thieboudienne mauritanien', 'Thieboudienne', 'Thieboudienne'),
    ('MR', 'Salade mauritanienne', 'Salade', 'Salad'),
    ('MU', 'Biryani mauricien', 'Biryani', 'Biryani'),
    ('NE', 'Salade nigérienne', 'Salade', 'Salad'),
    ('SD', 'Riz soudanais', 'Riz', 'Rice'),
    ('SD', 'Akara soudanaise', 'Akara', 'Akara'),
    ('SN', 'Chakchouka sénégalaise', 'Chakchouka', 'Chakchouka'),
    ('ST', 'Cachupa santoméenne', 'Cachupa', 'Cachupa'),
    ('TD', 'Kilichi tchadien', 'Kilichi', 'Kilichi'),
    ('TD', 'Tamia (Falafels tchadiens)', 'Tamia (Falafels)', 'Tamia (Falafels)'),
    ('TD', 'Riz au gras (Riz wolof tchadien)', 'Riz au gras (Riz wolof)', 'Rice with gras (rice wolof)'),
    ('TD', 'Chai (Thé tchadien)', 'Chai (Thé)', 'Chai (tea)'),
    ('TN', 'Couscous tunisien', 'Couscous', 'Couscous'),
    ('TN', 'Chakchouka tunisienne', 'Chakchouka', 'Chakchouka'),
    ('TN', 'Tajine tunisien', 'Tajine', 'Tajine'),
    ('TN', 'Sandwich tunisien', 'Sandwich', 'Sandwich'),
    ('TN', 'Salade tunisienne', 'Salade', 'Salad'),
)


def rename(apps: Any, schema_editor: Any) -> None:
    Dish = apps.get_model("nutrition", "Dish")
    for country, old, new, english in RENAMES:
        dish = Dish.objects.filter(country=country, name__fr=old).first()
        if dish is None or Dish.objects.filter(country=country, name__fr=new).exists():
            continue
        name = dict(dish.name or {})
        name["fr"] = new
        name["en"] = english
        dish.name = name
        dish.aliases = sorted({*dish.aliases, old}, key=lambda a: (a.casefold(), a))
        dish.search_text = search_text(dish.name, dish.aliases)
        dish.save(update_fields=["name", "aliases", "search_text", "updated_at"])


class Migration(migrations.Migration):
    dependencies = [("nutrition", "0001_initial")]

    operations = [migrations.RunPython(rename, migrations.RunPython.noop)]
