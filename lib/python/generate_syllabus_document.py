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

        # Render the template with the data
        doc.render(context)

        # Save the generated document
        doc.save(output_path)

        print(f"Document generated successfully: {output_path}")
        return True

    except Exception as e:
        print(f"Error generating document: {str(e)}", file=sys.stderr)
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
