from django.db import migrations, models


def publish_paid_plans(apps, schema_editor):
    """Comportement d'avant : toutes les offres sauf l'essai et le gratuit étaient affichées."""
    Plan = apps.get_model("billing", "Plan")
    Plan.objects.exclude(code__in=("trial", "free")).update(is_public=True)


class Migration(migrations.Migration):
    dependencies = [("billing", "0001_initial")]

    operations = [
        migrations.AddField(model_name="plan", name="is_public", field=models.BooleanField(default=False)),
        migrations.RunPython(publish_paid_plans, migrations.RunPython.noop),
    ]
