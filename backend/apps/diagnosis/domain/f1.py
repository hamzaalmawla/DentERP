"""The sections of a diagnosis (form F1) and their rules (ST-05, US-11).

The values come as plain data; the lists they refer to (medical history questions, tooth codes,
soft tissue sites, index surfaces) are configuration owned by setup, handed to the rules as an
``F1Lists``. A section is checked when it is saved (``check_sections``); whether every section
needed to submit is filled is checked on submit (``missing_sections``).
"""

from collections.abc import Iterable, Mapping
from dataclasses import dataclass, field

from apps.core.domain.errors import DomainError
from apps.core.domain.i18n import _

from .teeth import FdiTooth

# Medical history answer types (setup's ``AnswerType`` values).
YES_NO = "yes_no"
YES_NO_DETAILS = "yes_no_details"
TEXT = "text"
YES, NO = "yes", "no"

TEXT_MAX = 2000
NOTE_MAX = 500
ANSWER_MAX = 500


class Section:
    """The F1 sections, by the name the API uses for them."""

    CHIEF_COMPLAINT = "chief_complaint"
    MEDICAL_HISTORY = "medical_history"
    DENTAL_CHART = "tooth_findings"
    SOFT_TISSUE = "soft_tissue_findings"
    INDICES = "index_scores"
    XRAY = "xray_findings"
    DIAGNOSIS = "diagnosis_text"
    PLAN = "plan_items"


@dataclass(frozen=True, slots=True)
class HistoryAnswer:
    """The answer to one medical history question: ``yes`` / ``no`` (with details for
    ``yes_no_details``) or free text."""

    item_id: int
    answer: str
    details: str = ""


@dataclass(frozen=True, slots=True)
class ToothFinding:
    """One code on one tooth of the dental chart; a tooth may have several codes."""

    tooth: int
    code_id: int


@dataclass(frozen=True, slots=True)
class SoftTissueFinding:
    site_id: int
    is_normal: bool
    note: str = ""


@dataclass(frozen=True, slots=True)
class IndexScore:
    definition_id: int
    score: int


@dataclass(frozen=True, slots=True)
class PlanEntry:
    """A treatment plan item as the student writes it. ``id`` names an item already saved
    (kept and changed); without it a new item is added."""

    treatment_type_id: int
    teeth: tuple[int, ...] = ()
    note: str = ""
    id: int | None = None


@dataclass(frozen=True, slots=True)
class F1Changes:
    """The sections a draft update sends. ``None`` leaves a section as it is; a value
    replaces the whole section."""

    chief_complaint: str | None = None
    medical_history: tuple[HistoryAnswer, ...] | None = None
    tooth_findings: tuple[ToothFinding, ...] | None = None
    soft_tissue_findings: tuple[SoftTissueFinding, ...] | None = None
    soft_tissue_notes: str | None = None
    index_scores: tuple[IndexScore, ...] | None = None
    xray_findings: str | None = None
    xray_media_ids: tuple[int, ...] | None = None
    diagnosis_text: str | None = None
    plan_items: tuple[PlanEntry, ...] | None = None


@dataclass(frozen=True, slots=True)
class F1Lists:
    """The configuration the sections refer to (active rows only)."""

    answer_types: Mapping[int, str] = field(default_factory=dict)  # history item → answer type
    tooth_code_ids: frozenset[int] = frozenset()
    site_ids: frozenset[int] = frozenset()
    index_ranges: Mapping[int, tuple[int, int]] = field(default_factory=dict)  # (min, max)


def _invalid(code: str, message: str, field_name: str, **details) -> DomainError:
    return DomainError(code, message, {"field": field_name, **details})


def clean_text(value: str | None, field_name: str, limit: int = TEXT_MAX) -> str | None:
    """Trimmed text; ``text_too_long`` over ``limit``."""
    if value is None:
        return None
    text = value.strip()
    if len(text) > limit:
        raise _invalid("text_too_long", _("The text is too long."), field_name, limit=limit)
    return text


def _unique(keys: Iterable[object], field_name: str) -> None:
    seen = set()
    for key in keys:
        if key in seen:
            raise _invalid(
                "duplicate_entry",
                _("The same entry is given twice."),
                field_name,
                entry=str(key),
            )
        seen.add(key)


def is_positive(answer_type: str, answer: str) -> bool:
    """A "yes", or any text for a text question: what makes an alert question an alert."""
    if answer_type == TEXT:
        return bool(answer.strip())
    return answer == YES


def clean_history(answers: Iterable[HistoryAnswer], lists: F1Lists) -> tuple[HistoryAnswer, ...]:
    field_name = Section.MEDICAL_HISTORY
    cleaned = []
    for answer in answers:
        answer_type = lists.answer_types.get(answer.item_id)
        if answer_type is None:
            raise _invalid(
                "unknown_history_item",
                _("This medical history question does not exist."),
                field_name,
                item_id=answer.item_id,
            )
        value = (answer.answer or "").strip()
        details = clean_text(answer.details, field_name, NOTE_MAX) or ""
        if answer_type == TEXT:
            value = clean_text(value, field_name, ANSWER_MAX) or ""
            details = ""
        else:
            value = value.lower()
            if value not in (YES, NO):
                raise _invalid(
                    "invalid_answer",
                    _("Answer yes or no."),
                    field_name,
                    item_id=answer.item_id,
                )
            if answer_type == YES_NO:
                details = ""
        cleaned.append(HistoryAnswer(answer.item_id, value, details))
    _unique((a.item_id for a in cleaned), field_name)
    return tuple(cleaned)


def clean_teeth(findings: Iterable[ToothFinding], lists: F1Lists) -> tuple[ToothFinding, ...]:
    field_name = Section.DENTAL_CHART
    cleaned = []
    for finding in findings:
        tooth = FdiTooth.parse(finding.tooth, field=field_name)
        if finding.code_id not in lists.tooth_code_ids:
            raise _invalid(
                "unknown_tooth_code",
                _("This tooth code does not exist."),
                field_name,
                code_id=finding.code_id,
            )
        cleaned.append(ToothFinding(int(tooth), finding.code_id))
    _unique(((f.tooth, f.code_id) for f in cleaned), field_name)
    return tuple(sorted(cleaned, key=lambda f: (f.tooth, f.code_id)))


def clean_soft_tissue(
    findings: Iterable[SoftTissueFinding], lists: F1Lists
) -> tuple[SoftTissueFinding, ...]:
    field_name = Section.SOFT_TISSUE
    cleaned = []
    for finding in findings:
        if finding.site_id not in lists.site_ids:
            raise _invalid(
                "unknown_soft_tissue_site",
                _("This soft tissue site does not exist."),
                field_name,
                site_id=finding.site_id,
            )
        note = clean_text(finding.note, field_name, NOTE_MAX) or ""
        cleaned.append(SoftTissueFinding(finding.site_id, bool(finding.is_normal), note))
    _unique((f.site_id for f in cleaned), field_name)
    return tuple(cleaned)


def clean_indices(scores: Iterable[IndexScore], lists: F1Lists) -> tuple[IndexScore, ...]:
    """US-11: a score only within its definition's range."""
    field_name = Section.INDICES
    cleaned = []
    for score in scores:
        score_range = lists.index_ranges.get(score.definition_id)
        if score_range is None:
            raise _invalid(
                "unknown_index_definition",
                _("This index surface does not exist."),
                field_name,
                definition_id=score.definition_id,
            )
        low, high = score_range
        if isinstance(score.score, bool) or not low <= score.score <= high:
            raise _invalid(
                "index_score_out_of_range",
                _("The score must be between %(min)s and %(max)s."),
                field_name,
                definition_id=score.definition_id,
                min=low,
                max=high,
            )
        cleaned.append(score)
    _unique((s.definition_id for s in cleaned), field_name)
    return tuple(cleaned)


def clean_plan(entries: Iterable[PlanEntry]) -> tuple[PlanEntry, ...]:
    """Teeth must be FDI numbers (each once, in order). The treatment types are checked by the
    service (setup)."""
    field_name = Section.PLAN
    cleaned = []
    for entry in entries:
        teeth = sorted({int(FdiTooth.parse(t, field=field_name)) for t in entry.teeth})
        note = clean_text(entry.note, field_name, NOTE_MAX) or ""
        cleaned.append(PlanEntry(entry.treatment_type_id, tuple(teeth), note, entry.id))
    _unique((e.id for e in cleaned if e.id is not None), field_name)
    return tuple(cleaned)


@dataclass(frozen=True, slots=True)
class F1Filled:
    """What submit looks at: the sections as saved."""

    chief_complaint: str
    history_item_ids: frozenset[int]
    soft_tissue_site_ids: frozenset[int]
    diagnosis_text: str
    plan_item_count: int


def missing_sections(filled: F1Filled, lists: F1Lists) -> list[str]:
    """The sections needed to submit that are not filled (design section 9, guard of
    submit): the chief complaint, an answer to every medical history question, every soft
    tissue site examined, the diagnosis and at least one treatment plan item. The dental
    chart, the indices and the X-ray findings may stay empty (a healthy mouth, no X-ray)."""
    missing = []
    if not filled.chief_complaint.strip():
        missing.append(Section.CHIEF_COMPLAINT)
    if not set(lists.answer_types) <= filled.history_item_ids:
        missing.append(Section.MEDICAL_HISTORY)
    if not lists.site_ids <= filled.soft_tissue_site_ids:
        missing.append(Section.SOFT_TISSUE)
    if not filled.diagnosis_text.strip():
        missing.append(Section.DIAGNOSIS)
    if filled.plan_item_count == 0:
        missing.append(Section.PLAN)
    return missing


def require_sections(filled: F1Filled, lists: F1Lists) -> None:
    missing = missing_sections(filled, lists)
    if missing:
        raise DomainError(
            "sections_missing",
            _("Fill every required section before submitting."),
            {"sections": missing},
        )
