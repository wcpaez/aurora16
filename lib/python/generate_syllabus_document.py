#!/usr/bin/env python3
"""
Generate syllabus document from template using docxtpl.

Usage:
    python3 generate_syllabus_document.py <template_path> <data_json_path> <output_path>

Requirements:
    pip install docxtpl
"""

import sys
import json
from docxtpl import DocxTemplate
from docx.shared import Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml.ns import qn
from docx.oxml import OxmlElement


def set_cell_border(cell, **kwargs):
    """Set cell borders"""
    tc = cell._tc
    tcPr = tc.get_or_add_tcPr()

    for edge in ('start', 'top', 'end', 'bottom'):
        edge_data = kwargs.get(edge)
        if edge_data:
            tag = 'w:{}'.format(edge)
            element = OxmlElement(tag)
            for key in ["sz", "val", "color"]:
                if key in edge_data:
                    element.set(qn('w:{}'.format(key)), str(edge_data[key]))
            tcPr.append(element)


def add_week_rows_to_table(doc, weeks):
    """
    Find the weekly schedule table and add rows for each week.
    The table should have a header row and one template row.
    """
    # Find the table with "Semana" header (weekly schedule table)
    schedule_table = None
    for table in doc.tables:
        if len(table.rows) > 0 and len(table.rows[0].cells) >= 8:
            # Check if first cell contains "Semana"
            if "Semana" in table.rows[0].cells[0].text:
                schedule_table = table
                break

    if not schedule_table:
        print("Warning: Could not find weekly schedule table", file=sys.stderr)
        return

    # Remove the template row if it exists (row index 1)
    if len(schedule_table.rows) > 1:
        # Get the template row to copy its formatting
        template_row = schedule_table.rows[1]
        # Remove it
        schedule_table._element.remove(template_row._element)

    # Add a row for each week
    for week in weeks:
        row = schedule_table.add_row()
        cells = row.cells

        # Fill in the data
        cells[0].text = str(week.get('week_number', ''))
        cells[1].text = week.get('week_type_label', '')
        cells[2].text = f"{week.get('start_date', '')} - {week.get('end_date', '')}"
        cells[3].text = week.get('capacity_indicator', '-') if week.get('capacity_indicator') else '-'
        cells[4].text = week.get('learning_session', '-') if week.get('learning_session') else '-'
        cells[5].text = week.get('content_description', '-') if week.get('content_description') else '-'
        cells[6].text = week.get('session_indicators', '-') if week.get('session_indicators') else '-'
        cells[7].text = week.get('evaluation_instrument', '-') if week.get('evaluation_instrument') else '-'

        # Style the cells
        for i, cell in enumerate(cells):
            for paragraph in cell.paragraphs:
                if i == 0:  # Week number - center aligned
                    paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
                for run in paragraph.runs:
                    run.font.name = 'Inter'
                    run.font.size = Pt(9)
                    run.font.color.rgb = RGBColor(71, 85, 105)  # secondary-600

            # Add borders
            set_cell_border(
                cell,
                top={"sz": 6, "val": "single", "color": "E2E8F0"},
                bottom={"sz": 6, "val": "single", "color": "E2E8F0"},
                start={"sz": 6, "val": "single", "color": "E2E8F0"},
                end={"sz": 6, "val": "single", "color": "E2E8F0"}
            )


def generate_document(template_path, data_json_path, output_path):
    """
    Generate a Word document from a template and JSON data.

    Args:
        template_path: Path to the .docx template file
        data_json_path: Path to the JSON file with data
        output_path: Path where the generated document will be saved
    """
    try:
        # Load the template
        doc = DocxTemplate(template_path)

        # Load the data
        with open(data_json_path, 'r', encoding='utf-8') as f:
            context = json.load(f)

        # Extract weeks data before rendering
        weeks = context.get('weeks', [])

        # Remove weeks from context to avoid Jinja2 processing
        context_without_weeks = {k: v for k, v in context.items() if k != 'weeks'}

        # Render the template with the data (without weeks)
        doc.render(context_without_weeks)

        # Add week rows dynamically
        add_week_rows_to_table(doc, weeks)

        # Save the generated document
        doc.save(output_path)

        print(f"Document generated successfully: {output_path}")
        return True

    except Exception as e:
        print(f"Error generating document: {str(e)}", file=sys.stderr)
        import traceback
        traceback.print_exc()
        return False


if __name__ == "__main__":
    if len(sys.argv) != 4:
        print("Usage: python3 generate_syllabus_document.py <template_path> <data_json_path> <output_path>")
        sys.exit(1)

    template_path = sys.argv[1]
    data_json_path = sys.argv[2]
    output_path = sys.argv[3]

    success = generate_document(template_path, data_json_path, output_path)
    sys.exit(0 if success else 1)
