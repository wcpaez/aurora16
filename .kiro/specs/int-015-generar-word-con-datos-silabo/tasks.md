# Implementation Plan

- [x] INT-015-BOLT-001: Crear template Word base con estructura completa del sílabo
  - Crear archivo syllabus_template_sample.docx en docs/templates/
  - Diseñar estructura del documento con secciones: encabezado institucional, información general, sumilla, competencias, capacidades, cronograma semanal, metodología, recursos, evaluación, instrumentos de evaluación, bibliografía
  - Aplicar formato profesional con estilos consistentes (títulos, párrafos, tablas)
  - Usar fuentes y espaciado apropiados para documento académico
  - _Requirements: INT-015-2, INT-015-4_

- [x] INT-015-BOLT-002: Insertar variables simples en el template
  - [x] 2.1 Agregar variables de organización y programa académico
    - Insertar {{organization_name}}, {{academic_program_name}}, {{curriculum_plan_name}}
    - Agregar bloque condicional para {{modular_certification_name}} (opcional)
    - _Requirements: INT-015-1, INT-015-2_
  - [x] 2.2 Agregar variables de unidad didáctica
    - Insertar {{didactic_unit_name}}, {{didactic_unit_code}}
    - Agregar {{theoretical_credits}}, {{practical_credits}}, {{total_credits}}
    - Agregar {{theoretical_hours}}, {{practical_hours}}, {{total_hours}}
    - _Requirements: INT-015-1, INT-015-2_
  - [x] 2.3 Agregar variables de oferta de curso e instructor
    - Insertar {{section_code}}, {{full_code}}, {{modality}}
    - Agregar bloque condicional para {{capacity}} (opcional)
    - Insertar {{instructor_name}}, {{instructor_email}}, {{shift}}
    - Agregar {{start_date}}, {{academic_period_name}}, {{academic_approach}}
    - _Requirements: INT-015-1, INT-015-2_

- [ ] INT-015-BOLT-003: Implementar loop para secciones del sílabo
  - Crear tabla o estructura para iterar sobre sections array
  - Agregar loop Jinja2: {% for section in sections %}
  - Insertar {{section.type_label}} como título de sección
  - Insertar {{section.content}} como contenido de sección
  - Cerrar loop: {% endfor %}
  - Manejar secciones sin content con bloque condicional
  - _Requirements: INT-015-1, INT-015-2, INT-015-4_

- [ ] INT-015-BOLT-004: Implementar tabla de cronograma semanal
  - Crear tabla con columnas: Semana, Tipo, Fechas, Indicador de Capacidad, Sesión de Aprendizaje, Descripción de Contenido, Indicadores de Sesión, Instrumento de Evaluación
  - Agregar loop Jinja2: {% for week in weeks %}
  - Insertar variables de semana en cada columna de la tabla
  - Cerrar loop: {% endfor %}
  - Aplicar formato de tabla profesional con bordes y colores alternados
  - _Requirements: INT-015-1, INT-015-2, INT-015-4_

- [ ] INT-015-BOLT-005: Crear documentación de variables del template
  - Crear archivo docs/SYLLABUS_TEMPLATE_VARIABLES.md
  - Documentar todas las variables simples con tipo de dato y descripción
  - Documentar estructura del array sections con todos sus campos
  - Documentar estructura del array weeks con todos sus campos
  - Indicar claramente qué variables son opcionales (pueden ser nil)
  - Incluir ejemplos de valores para cada variable
  - _Requirements: INT-015-5_

- [ ] INT-015-BOLT-006: Crear guía de creación de templates
  - Crear archivo docs/SYLLABUS_TEMPLATE_GUIDE.md
  - Explicar cómo crear un template Word desde cero
  - Documentar sintaxis Jinja2 para variables simples: {{variable}}
  - Documentar sintaxis Jinja2 para loops: {% for item in items %}...{% endfor %}
  - Documentar sintaxis Jinja2 para condicionales: {% if variable %}...{% endif %}
  - Incluir ejemplos de secciones comunes del sílabo
  - Explicar cómo manejar valores opcionales sin romper el documento
  - Incluir tips de formato y estilos en Word
  - Agregar sección de troubleshooting para errores comunes
  - _Requirements: INT-015-5_
