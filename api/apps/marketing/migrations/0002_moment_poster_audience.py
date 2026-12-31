from django.db import migrations, models


class Migration(migrations.Migration):
    dependencies = [("marketing", "0001_initial")]

    operations = [
        migrations.AddField(
            model_name="moment", name="poster_key", field=models.CharField(blank=True, max_length=255)
        ),
        migrations.AddField(
            model_name="moment",
            name="audience",
            field=models.CharField(choices=[("all", "All"), ("free", "Free")], default="all", max_length=4),
        ),
    ]
