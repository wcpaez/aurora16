#!/usr/bin/env python3
"""
Generate learning session document from template using docxtpl.

Usage:
    python3 generate_learning_session_document.py <template_path> <data_json_path> <output_path>

Requirements:
    pip install docxtpl
"""

import sys
import json
from docxtpl import DocxTemplate


SECTION_TYPES = (
    "general_info",
    "didactic_sequence",
    "evaluation_activities",
    "checklist",
)


def flatten_sections(context):
    """
    Expose each learning session section as flat keys in the context so the
    Word template can reference them directly via Jinja2 (e.g.
    {{ didactic_sequence_content }}, {{ checklist_label }}).

    Also keeps the `sections` list so templates can iterate if preferred.
    """
    sections_by_type = {
        section.get("type"): section
        for section in context.get("sections", [])
        if section.get("type")
    }

    for section_type in SECTION_TYPES:
        section = sections_by_type.get(section_type, {})
        context[f"{section_type}_content"] = section.get("content") or ""
        context[f"{section_type}_label"] = section.get("type_label") or ""
        context[f"{section_type}_position"] = section.get("position") or ""

    return context


def generate_document(template_path, data_json_path, output_path):
    """
    Generate a Word document from a template and JSON data.

    Args:
        template_path: Path to the .docx template file
        data_json_path: Path to the JSON file with learning session data
        output_path: Path where the generated document will be saved
    """
    try:
        doc = DocxTemplate(template_path)

        with open(data_json_path, "r", encoding="utf-8") as f:
            context = json.load(f)

        context = flatten_sections(context)

        doc.render(context)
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
        print(
            "Usage: python3 generate_learning_session_document.py "
            "<template_path> <data_json_path> <output_path>"
        )
        sys.exit(1)

    template_path = sys.argv[1]
    data_json_path = sys.argv[2]
    output_path = sys.argv[3]

    success = generate_document(template_path, data_json_path, output_path)
    sys.exit(0 if success else 1)
