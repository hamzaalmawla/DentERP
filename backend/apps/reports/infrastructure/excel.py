"""Excel adapter of the report pages (DB-15): writes the table a page shows to an .xlsx file,
with openpyxl. The page builds the table once and gives the same rows to the screen and to
this adapter, so the export always matches what is on screen."""

from collections.abc import Sequence
from io import BytesIO

from openpyxl import Workbook
from openpyxl.styles import Font
from openpyxl.utils import get_column_letter

Cell = str | int | float | None


class ExcelReport:
    def write(
        self,
        *,
        title: str,
        subtitle: str,
        headers: Sequence[str],
        rows: Sequence[Sequence[Cell]],
        right_to_left: bool = False,
    ) -> bytes:
        """One sheet: the title, the filters, an empty line, then the header and the rows."""
        workbook = Workbook()
        sheet = workbook.active
        sheet.title = _sheet_title(title)
        sheet.sheet_view.rightToLeft = right_to_left
        sheet.append([title])
        sheet["A1"].font = Font(bold=True, size=14)
        sheet.append([subtitle])
        sheet.append([])
        sheet.append(list(headers))
        for cell in sheet[4]:
            cell.font = Font(bold=True)
        for row in rows:
            sheet.append(list(row))
        for index, header in enumerate(headers, start=1):
            width = max([len(str(header))] + [len(str(row[index - 1] or "")) for row in rows] + [8])
            sheet.column_dimensions[get_column_letter(index)].width = min(width + 2, 60)
        sheet.freeze_panes = "A5"
        buffer = BytesIO()
        workbook.save(buffer)
        return buffer.getvalue()


def _sheet_title(title: str) -> str:
    r"""Excel sheet names: at most 31 characters, without ``[]:*?/\``."""
    cleaned = "".join(" " if ch in "[]:*?/\\" else ch for ch in title).strip()
    return cleaned[:31] or "Report"
