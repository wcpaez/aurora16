#!/usr/bin/env python3
"""
Script to create a Word template for syllabus generation with Jinja2 variables.
This template will be used by docxtpl to generate actual syllabus documents.
"""

from docx import Document
from docx.shared import Pt, Inches, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml.ns import qn
from docx.oxml import OxmlElement
import sys
import os


def set_cell_border(cell, **kwargs):
    """
    Set cell borders
    Usage:
    set_cell_border(
        cell,
        top={"sz": 12, "val": "single", "color": "#000000"},
        bottom={"sz": 12, "val": "single", "color": "#000000"},
        start={"sz": 12, "val": "single", "color": "#000000"},
        end={"sz": 12, "val": "single", "color": "#000000"},
    )
    """
    tc = cell._tc
    tcPr = tc.get_or_add_tcPr()

    for edge in ('start', 'top', 'end', 'bottom', 'insideH', 'insideV'):
        edge_data = kwargs.get(edge)
        if edge_data:
            tag = 'w:{}'.format(edge)
            element = OxmlElement(tag)
            for key in ["sz", "val", "color", "space", "shadow"]:
                if key in edge_data:
                    element.set(qn('w:{}'.format(key)), str(edge_data[key]))
            tcPr.append(element)


def add_heading_with_style(doc, text, level=1):
    """Add a heading with custom styling"""
    heading = doc.add_heading(text, level=level)
    heading.alignment = WD_ALIGN_PARAGRAPH.LEFT

    # Style the heading
    for run in heading.runs:
        run.font.name = 'Merriweather'
        run.font.color.rgb = RGBColor(15, 23, 42)  # primary-900
        if level == 1:
            run.font.size = Pt(16)
            run.font.bold = True
        elif level == 2:
            run.font.size = Pt(14)
            run.font.bold = True
        else:
            run.font.size = Pt(12)
            run.font.bold = True

    return heading


def add_paragraph_with_style(doc, text, bold=False, italic=False):
    """Add a paragraph with custom styling"""
    para = doc.add_paragraph(text)

    for run in para.runs:
        run.font.name = 'Inter'
        run.font.size = Pt(11)
        run.font.color.rgb = RGBColor(100, 116, 139)  # neutral-500
        if bold:
            run.font.bold = True
        if italic:
            run.font.italic = True

    return para


def create_syllabus_template():
    """Create the syllabus template with Jinja2 variables"""
    doc = Document()

    # Set default font
    style = doc.styles['Normal']
    font = style.font
    font.name = 'Inter'
    font.size = Pt(11)

    # ========================================
    # ENCABEZADO INSTITUCIONAL
    # ========================================
    header = doc.sections[0].header
    header_para = header.paragraphs[0]
    header_para.text = '{{organization_name}}'
    header_para.alignment = WD_ALIGN_PARAGRAPH.CENTER
    for run in header_para.runs:
        run.font.name = 'Merriweather'
        run.font.size = Pt(14)
        run.font.bold = True
        run.font.color.rgb = RGBColor(15, 23, 42)

    # Add program name in header
    header_para2 = header.add_paragraph('{{academic_program_name}}')
    header_para2.alignment = WD_ALIGN_PARAGRAPH.CENTER
    for run in header_para2.runs:
        run.font.name = 'Inter'
        run.font.size = Pt(11)
        run.font.color.rgb = RGBColor(100, 116, 139)

    # ========================================
    # TÍTULO DEL DOCUMENTO
    # ========================================
    title = doc.add_heading('SÍLABO', level=0)
    title.alignment = WD_ALIGN_PARAGRAPH.CENTER
    for run in title.runs:
        run.font.name = 'Merriweather'
        run.font.size = Pt(18)
        run.font.bold = True
        run.font.color.rgb = RGBColor(15, 23, 42)

    doc.add_paragraph()  # Spacing

    # ========================================
    # I. INFORMACIÓN GENERAL
    # ========================================
    add_heading_with_style(doc, 'I. INFORMACIÓN GENERAL', level=1)

    # Create information table
    table = doc.add_table(rows=16, cols=2)
    table.style = 'Light Grid Accent 1'

    # Set column widths
    for row in table.rows:
        row.cells[0].width = Inches(2.5)
        row.cells[1].width = Inches(4.0)

    # Fill table with data
    info_data = [
        ('Programa de Estudios:', '{{academic_program_name}}'),
        ('Plan Curricular:', '{{curriculum_plan_name}}'),
        ('Módulo:', '{% if modular_certification_name %}{{modular_certification_name}}{% else %}N/A{% endif %}'),
        ('Unidad Didáctica:', '{{didactic_unit_name}}'),
        ('Código:', '{{didactic_unit_code}}'),
        ('Créditos:', '{{total_credits}} ({{theoretical_credits}} teóricos + {{practical_credits}} prácticos)'),
        ('Horas:', '{{total_hours}} ({{theoretical_hours}} teóricas + {{practical_hours}} prácticas)'),
        ('Sección:', '{{section_code}}'),
        ('Código Completo:', '{{full_code}}'),
        ('Modalidad:', '{{modality}}'),
        ('Capacidad:', '{% if capacity %}{{capacity}} estudiantes{% else %}N/A{% endif %}'),
        ('Docente:', '{{instructor_name}}'),
        ('Email:', '{{instructor_email}}'),
        ('Turno:', '{{shift}}'),
        ('Período Académico:', '{{academic_period_name}} (inicio: {{start_date}})'),
        ('Enfoque Académico:', '{% if academic_approach %}{{academic_approach}}{% else %}N/A{% endif %}'),
    ]

    for i, (label, value) in enumerate(info_data):
        row = table.rows[i]
        row.cells[0].text = label
        row.cells[1].text = value

        # Style cells
        for cell in row.cells:
            for paragraph in cell.paragraphs:
                for run in paragraph.runs:
                    run.font.name = 'Inter'
                    run.font.size = Pt(10)

        # Bold labels
        for run in row.cells[0].paragraphs[0].runs:
            run.font.bold = True

    doc.add_paragraph()  # Spacing

    # ========================================
    # II. SUMILLA
    # ========================================
    add_heading_with_style(doc, 'II. SUMILLA', level=1)
    doc.add_paragraph('{% for section in sections %}{% if section.type == "summary" %}{{section.content}}{% endif %}{% endfor %}')
    doc.add_paragraph()

    # ========================================
    # III. COMPETENCIA DE LA UNIDAD DIDÁCTICA
    # ========================================
    add_heading_with_style(doc, 'III. COMPETENCIA DE LA UNIDAD DIDÁCTICA', level=1)
    doc.add_paragraph('{% for section in sections %}{% if section.type == "competency_unit" %}{{section.content}}{% endif %}{% endfor %}')
    doc.add_paragraph()

    # ========================================
    # IV. CAPACIDADES E INDICADORES DE LOGRO
    # ========================================
    add_heading_with_style(doc, 'IV. CAPACIDADES E INDICADORES DE LOGRO', level=1)
    doc.add_paragraph('{% for section in sections %}{% if section.type == "capabilities" %}{{section.content}}{% endif %}{% endfor %}')
    doc.add_paragraph()

    # ========================================
    # V. CRONOGRAMA SEMANAL
    # ========================================
    add_heading_with_style(doc, 'V. CRONOGRAMA SEMANAL', level=1)

    # Create weekly schedule table with header only
    # The data rows will be added dynamically by the rendering process
    schedule_table = doc.add_table(rows=1, cols=8)
    schedule_table.style = 'Light Grid Accent 1'
    schedule_table.autofit = False

    # Set column widths for better readability
    widths = [Inches(0.6), Inches(0.8), Inches(1.2), Inches(1.3), Inches(1.0),
              Inches(1.5), Inches(1.3), Inches(1.0)]
    for row in schedule_table.rows:
        for idx, width in enumerate(widths):
            row.cells[idx].width = width

    # Header row
    header_cells = schedule_table.rows[0].cells
    headers = ['Semana', 'Tipo', 'Fechas', 'Indicador de Capacidad', 'Sesión de Aprendizaje',
               'Descripción de Contenido', 'Indicadores de Sesión', 'Instrumento de Evaluación']

    for i, header_text in enumerate(headers):
        header_cells[i].text = header_text
        for paragraph in header_cells[i].paragraphs:
            paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
            for run in paragraph.runs:
                run.font.bold = True
                run.font.name = 'Inter'
                run.font.size = Pt(9)
                run.font.color.rgb = RGBColor(15, 23, 42)

        # Set background color for header
        shading_elm = OxmlElement('w:shd')
        shading_elm.set(qn('w:fill'), 'E2E8F0')  # neutral-200
        header_cells[i]._element.get_or_add_tcPr().append(shading_elm)

        # Add borders to header cells
        set_cell_border(
            header_cells[i],
            top={"sz": 12, "val": "single", "color": "CBD5E1"},
            bottom={"sz": 12, "val": "single", "color": "CBD5E1"},
            start={"sz": 12, "val": "single", "color": "CBD5E1"},
            end={"sz": 12, "val": "single", "color": "CBD5E1"}
        )

    # Add template row (will be removed and replaced with actual data during rendering)
    # This row serves as a placeholder to show the structure
    row_cells = schedule_table.add_row().cells

    # Set column widths for data row
    for idx, width in enumerate(widths):
        row_cells[idx].width = width

    row_cells[0].text = 'TEMPLATE_ROW'
    row_cells[1].text = ''
    row_cells[2].text = ''
    row_cells[3].text = ''
    row_cells[4].text = ''
    row_cells[5].text = ''
    row_cells[6].text = ''
    row_cells[7].text = ''

    # Style data cells
    for i, cell in enumerate(row_cells):
        for paragraph in cell.paragraphs:
            if i == 0:  # Week number - center aligned
                paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
            for run in paragraph.runs:
                run.font.name = 'Inter'
                run.font.size = Pt(9)
                run.font.color.rgb = RGBColor(71, 85, 105)  # secondary-600

        # Add borders to data cells
        set_cell_border(
            cell,
            top={"sz": 6, "val": "single", "color": "E2E8F0"},
            bottom={"sz": 6, "val": "single", "color": "E2E8F0"},
            start={"sz": 6, "val": "single", "color": "E2E8F0"},
            end={"sz": 6, "val": "single", "color": "E2E8F0"}
        )

    doc.add_paragraph()  # Spacing

    # ========================================
    # VI. METODOLOGÍA
    # ========================================
    add_heading_with_style(doc, 'VI. METODOLOGÍA', level=1)
    doc.add_paragraph('{% for section in sections %}{% if section.type == "methodology" %}{{section.content}}{% endif %}{% endfor %}')
    doc.add_paragraph()

    # ========================================
    # VII. AMBIENTES Y RECURSOS
    # ========================================
    add_heading_with_style(doc, 'VII. AMBIENTES Y RECURSOS', level=1)
    doc.add_paragraph('{% for section in sections %}{% if section.type == "resources" %}{{section.content}}{% endif %}{% endfor %}')
    doc.add_paragraph()

    # ========================================
    # VIII. EVALUACIÓN
    # ========================================
    add_heading_with_style(doc, 'VIII. EVALUACIÓN', level=1)
    doc.add_paragraph('{% for section in sections %}{% if section.type == "evaluation" %}{{section.content}}{% endif %}{% endfor %}')
    doc.add_paragraph()

    # ========================================
    # IX. TÉCNICAS E INSTRUMENTOS DE EVALUACIÓN
    # ========================================
    add_heading_with_style(doc, 'IX. TÉCNICAS E INSTRUMENTOS DE EVALUACIÓN', level=1)
    doc.add_paragraph('{% for section in sections %}{% if section.type == "evaluation_instruments" %}{{section.content}}{% endif %}{% endfor %}')
    doc.add_paragraph()

    # ========================================
    # X. FUENTES DE INFORMACIÓN / BIBLIOGRAFÍA
    # ========================================
    add_heading_with_style(doc, 'X. FUENTES DE INFORMACIÓN / BIBLIOGRAFÍA', level=1)
    doc.add_paragraph('{% for section in sections %}{% if section.type == "bibliography" %}{{section.content}}{% endif %}{% endfor %}')
    doc.add_paragraph()

    # ========================================
    # FOOTER
    # ========================================
    footer = doc.sections[0].footer
    footer_para = footer.paragraphs[0]
    footer_para.text = 'Generado por Aurora16 - {{organization_name}}'
    footer_para.alignment = WD_ALIGN_PARAGRAPH.CENTER
    for run in footer_para.runs:
        run.font.name = 'Inter'
        run.font.size = Pt(9)
        run.font.color.rgb = RGBColor(148, 163, 184)  # neutral-400

    return doc


def main():
    """Main function to create and save the template"""
    if len(sys.argv) > 1:
        output_path = sys.argv[1]
    else:
        output_path = 'docs/templates/syllabus_template_sample.docx'

    # Create output directory if it doesn't exist
    os.makedirs(os.path.dirname(output_path), exist_ok=True)

    # Create the template
    print(f"Creating syllabus template...")
    doc = create_syllabus_template()

    # Save the template
    doc.save(output_path)
    print(f"✓ Template created successfully: {output_path}")
    print(f"  This template includes:")
    print(f"  - Institutional header with organization and program")
    print(f"  - General information section with all course details")
    print(f"  - 10 syllabus sections with Jinja2 loops")
    print(f"  - Weekly schedule table with Jinja2 loop for weeks")
    print(f"  - Professional formatting with consistent styles")
    print(f"  - All Jinja2 variables ready for docxtpl rendering")


if __name__ == '__main__':
    main()
