"""P1.6: students enrolled before the workcards module existed get their work cards, numbered
per term in the order they were enrolled. Enrolling a student from now on makes the card."""

from django.db import migrations


def create_cards(apps, schema_editor):
    Enrollment = apps.get_model("academics", "Enrollment")
    WorkCard = apps.get_model("workcards", "WorkCard")
    have = set(WorkCard.objects.values_list("enrollment_id", flat=True))
    next_no: dict[int, int] = {}
    for card in WorkCard.objects.all():
        if card.card_no.isdigit():
            next_no[card.term_id] = max(next_no.get(card.term_id, 0), int(card.card_no))
    for enrollment in Enrollment.objects.filter(is_active=True).order_by("term_id", "id"):
        if enrollment.pk in have:
            continue
        number = next_no.get(enrollment.term_id, 0) + 1
        next_no[enrollment.term_id] = number
        WorkCard.objects.create(
            enrollment_id=enrollment.pk,
            student_id=enrollment.student_id,
            course_id=enrollment.course_id,
            term_id=enrollment.term_id,
            card_no=str(number),
        )


class Migration(migrations.Migration):
    dependencies = [
        ("workcards", "0001_initial"),
        ("academics", "0001_initial"),
    ]

    operations = [migrations.RunPython(create_cards, migrations.RunPython.noop)]
