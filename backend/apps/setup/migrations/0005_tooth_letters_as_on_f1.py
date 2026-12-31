"""The first defaults gave three tooth letters another meaning than the paper F1 (M-09-Den-F1).

Corrects E, U and P where the first default is still in place; a meaning changed in the
dashboard is kept. Then raises the version of the lists, so the app loads them again."""

from django.db import migrations

LOOKUPS_VERSION_KEY = "lookups_version"

# letter: (first default, meaning on the paper form), each as (Arabic, English)
CORRECTIONS = {
    "E": (("قلع مستطب", "Extraction indicated"), ("معالج لبياً", "Root canal treated")),
    "U": (("غير بازغ", "Unerupted"), ("منطمر", "Impacted")),
    "P": (("دعامة جسر (دمية)", "Pontic"), ("لبني", "Primary tooth")),
}


def correct_letters(apps, schema_editor):
    ToothCode = apps.get_model("setup", "ToothCode")
    SystemSetting = apps.get_model("setup", "SystemSetting")
    corrected = False
    for letter, ((old_ar, old_en), (new_ar, new_en)) in CORRECTIONS.items():
        # _base_manager: deactivated rows too
        for code in ToothCode._base_manager.filter(
            letter=letter, meaning_ar=old_ar, meaning_en=old_en
        ):
            code.meaning_ar, code.meaning_en = new_ar, new_en
            code.save()
            corrected = True
    if corrected:
        row, _created = SystemSetting._base_manager.get_or_create(
            key=LOOKUPS_VERSION_KEY, defaults={"value": 1}
        )
        row.value = int(row.value or 1) + 1
        row.save()


class Migration(migrations.Migration):
    dependencies = [("setup", "0004_sensor_upload_key")]

    operations = [migrations.RunPython(correct_letters, migrations.RunPython.noop)]
