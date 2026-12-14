"""Produit web par agrégateur (`web_product_ids`) à la place de l'unique `web_price_id`."""

from typing import Any

from django.db import migrations, models


def forwards(apps: Any, schema_editor: Any) -> None:
    Plan = apps.get_model("billing", "Plan")
    for plan in Plan.objects.exclude(web_price_id=""):
        provider = "stripe" if plan.web_price_id.startswith("price_") else "chariow"
        plan.web_product_ids = {provider: plan.web_price_id}
        plan.save(update_fields=["web_product_ids"])


def backwards(apps: Any, schema_editor: Any) -> None:
    Plan = apps.get_model("billing", "Plan")
    for plan in Plan.objects.all():
        ids = plan.web_product_ids or {}
        plan.web_price_id = str(ids.get("chariow") or ids.get("stripe") or "")[:120]
        plan.save(update_fields=["web_price_id"])


class Migration(migrations.Migration):
    dependencies = [
        ("billing", "0002_plan_is_public"),
    ]

    operations = [
        migrations.AddField(
            model_name="plan",
            name="web_product_ids",
            field=models.JSONField(blank=True, default=dict),
        ),
        migrations.RunPython(forwards, backwards),
        migrations.RemoveField(model_name="plan", name="web_price_id"),
    ]
