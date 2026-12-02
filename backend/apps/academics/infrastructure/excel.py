"""Excel adapter of the student and enrollment imports (SRS section 9, DB-03): reads the rows of
an .xlsx file and writes the downloadable templates, with openpyxl.

The services check every row; this adapter only finds the columns by their header and turns
the sheet into ``SheetRow`` values. A header is recognised in Arabic or English, or by the
column's name (``university_id``), so a template downloaded in either language imports.
"""

from collections.abc import Mapping, Sequence
from io import BytesIO
from typing import BinaryIO
from zipfile import BadZipFile

from openpyxl import Workbook, load_workbook
from openpyxl.styles import Font
from openpyxl.utils.exceptions import InvalidFileException

from apps.academics.application.dtos import SheetRow
from apps.academics.domain.errors import InvalidValueError
from apps.core.domain.i18n import _

# Each column's header in Arabic and English.
HEADERS: Mapping[str, tuple[str, str]] = {
    "university_id": ("الرقم الجامعي", "University ID"),
    "full_name_ar": ("الاسم الكامل (عربي)", "Full name (Arabic)"),
    "full_name_en": ("الاسم الكامل (إنكليزي)", "Full name (English)"),
    "mobile": ("الجوال", "Mobile"),
    "study_year": ("السنة الدراسية", "Study year"),
    "course_code": ("رمز المقرر", "Course code"),
    "term": ("الفصل", "Term"),
}

MAX_ROWS = 5000


def _normal(text: object) -> str:
    return " ".join(str(text or "").replace("_", " ").split()).casefold()


def _column_of(header: object) -> str | None:
    wanted = _normal(header)
    for column, (arabic, english) in HEADERS.items():
        if wanted in {_normal(column), _normal(arabic), _normal(english)}:
            return column
    return None


def _file_error() -> InvalidValueError:
    return InvalidValueError(
        "import_file_invalid", _("The file is not an Excel workbook (.xlsx)."), "file"
    )


class ExcelSheets:
    def read(self, file: BinaryIO, columns: Sequence[str]) -> list[SheetRow]:
        """The rows of the first sheet under its header row, by column name. Empty rows are
        left out. ``import_columns_missing`` names the columns the header lacks."""
        try:
            workbook = load_workbook(file, read_only=True, data_only=True)
        except (BadZipFile, InvalidFileException, OSError, KeyError, ValueError):
            raise _file_error() from None
        try:
            sheet = workbook.worksheets[0]
            rows = sheet.iter_rows(values_only=True)
            header = next(rows, ())
            positions = {}
            for index, title in enumerate(header):
                column = _column_of(title)
                if column in columns and column not in positions:
                    positions[column] = index
            missing = [HEADERS[c][1] for c in columns if c not in positions]
            if missing:
                raise InvalidValueError(
                    "import_columns_missing",
                    _("The file lacks these columns: %(columns)s. Use the template."),
                    "file",
                    columns=", ".join(missing),
                )
            found = []
            for number, cells in enumerate(rows, start=2):
                values = {
                    column: cells[index] if index < len(cells) else None
                    for column, index in positions.items()
                }
                if all(value is None or str(value).strip() == "" for value in values.values()):
                    continue
                found.append(SheetRow(number, values))
                if len(found) > MAX_ROWS:
                    raise InvalidValueError(
                        "import_too_many_rows",
                        _("A file may hold at most %(max)s rows."),
                        "file",
                        max=MAX_ROWS,
                    )
            return found
        finally:
            workbook.close()

    def template(self, columns: Sequence[str], *, language: str) -> bytes:
        """An empty workbook with the header row in ``language`` (ar or en)."""
        workbook = Workbook()
        sheet = workbook.active
        sheet.title = "data"
        if language == "ar":
            sheet.sheet_view.rightToLeft = True
        side = 0 if language == "ar" else 1
        for index, column in enumerate(columns, start=1):
            cell = sheet.cell(row=1, column=index, value=HEADERS[column][side])
            cell.font = Font(bold=True)
            sheet.column_dimensions[cell.column_letter].width = 26
        output = BytesIO()
        workbook.save(output)
        return output.getvalue()
