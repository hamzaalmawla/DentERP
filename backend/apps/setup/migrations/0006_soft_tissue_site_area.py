"""Each soft tissue site gets its place on the app's 3D mouth.

Sets it for the sites that still have their default names; the others stay "not on the model"
until someone chooses it in the dashboard. Then raises the version of the lists, so the app
loads them again."""

from django.db import migrations, models

LOOKUPS_VERSION_KEY = "lookups_version"

# (Arabic, English) default name: place on the model
AREAS = {
    ("الشفتان", "Lips"): "lips",
    ("مخاطية الخد", "Buccal mucosa"): "cheeks",
    ("اللثة", "Gingiva"): "gums",
    ("اللسان", "Tongue"): "tongue",
    ("قاع الفم", "Floor of the mouth"): "floor",
    ("قبة الحنك الصلبة", "Hard palate"): "hard_palate",
    ("قبة الحنك الرخوة", "Soft palate"): "soft_palate",
    ("البلعوم الفموي واللوزتان", "Oropharynx and tonsils"): "throat",
}


def place_default_sites(apps, schema_editor):
    SoftTissueSite = apps.get_model("setup", "SoftTissueSite")
    SystemSetting = apps.get_model("setup", "SystemSetting")
    placed = False
    for (name_ar, name_en), area in AREAS.items():
        # _base_manager: deactivated rows too
        for site in SoftTissueSite._base_manager.filter(
            name_ar=name_ar, name_en=name_en, area="other"
        ):
            site.area = area
            site.save()
            placed = True
    if placed:
        row, _created = SystemSetting._base_manager.get_or_create(
            key=LOOKUPS_VERSION_KEY, defaults={"value": 1}
        )
        row.value = int(row.value or 1) + 1
        row.save()


class Migration(migrations.Migration):
    dependencies = [("setup", "0005_tooth_letters_as_on_f1")]

    operations = [
        migrations.AddField(
            model_name="softtissuesite",
            name="area",
            field=models.CharField(
                choices=[
                    ("lips", "Lips"),
                    ("cheeks", "Cheeks"),
                    ("gums", "Gums"),
                    ("tongue", "Tongue"),
                    ("floor", "Floor of the mouth"),
                    ("hard_palate", "Hard palate"),
                    ("soft_palate", "Soft palate"),
                    ("throat", "Throat and tonsils"),
                    ("other", "Not on the model"),
                ],
                default="other",
                help_text="The app turns the 3D mouth to this place.",
                max_length=20,
                verbose_name="place on the 3D mouth",
            ),
        ),
        migrations.RunPython(place_default_sites, migrations.RunPython.noop),
    ]
