# Implementation Plan

- [x] INT-019-BOLT-001: Crear partial para información general de sesión de aprendizaje
  - Crear archivo `app/views/app/learning_sessions/_learning_session_general_info.html.erb`
  - Extraer todas las variables de datos a través de la cadena de relaciones: week → syllabus → teaching_assignment → course_offering → didactic_unit / academic_period
  - Implementar lógica de cálculo para semestre romano (I-VI) y horas semanales (total_hours / 16)
  - Implementar manejo de valores nulos con safe navigation operator (`&.`) y fallback a "-"
  - Implementar truncado de texto largo a 200 caracteres para competencias, indicadores y descripciones
  - Implementar lógica para tipo de actividad (case statement para week_type: regular, recovery_process, recovery_evaluation)
  - _Requirements: INT-019-2, INT-019-3, INT-019-4, INT-019-5, INT-019-6_

- [x] INT-019-BOLT-002: Implementar estructura de tabla HTML en el partial
  - Crear tabla con estructura de dos columnas: label (40%) y value (60%)
  - Aplicar clases de Tailwind CSS del Design System: border-neutral-200, rounded-lg, text-xs md:text-sm
  - Implementar 15 filas de datos con bg-neutral-50 para labels y text-neutral-900 para values
  - Agregar clase overflow-x-auto para scroll horizontal en mobile
  - Establecer min-width de 400px para la tabla
  - Escribir todas las etiquetas directamente en español (NO usar i18n)
  - _Requirements: INT-019-1, INT-019-7, INT-019-8_

- [ ] INT-019-BOLT-003: Poblar las primeras 5 filas de la tabla
  - Fila 1.1: "Programa de Estudios" - `academic_program.name`
  - Fila 1.2: "Módulo formativo" - `modular_certification&.name || "-"`
  - Fila 1.3: "Competencia del módulo" - `modular_certification&.competencies&.truncate(200) || "-"`
  - Fila 1.4: "Competencia para la empleabilidad" - `academic_program.employability_competencies&.first&.truncate(200) || "-"`
  - Fila 1.5: "Unidad Didáctica" - `didactic_unit.name`
  - Escribir etiquetas directamente en español en el HTML
  - _Requirements: INT-019-2, INT-019-3_

- [ ] INT-019-BOLT-004: Poblar las filas 6-10 de la tabla
  - Fila 1.6: "Periodo Lectivo" - `academic_period.code`
  - Fila 1.7: "Periodo Académico" - `semester_roman` (calculado)
  - Fila 1.8: "Capacidad de la unidad didáctica" - `didactic_unit.capacity_description&.truncate(200) || "-"`
  - Fila 1.9: "Indicador de logro de la capacidad" - extraer de `didactic_unit.indicators[0]["description"]` con manejo de nil
  - Fila 1.10: "Indicador de logro vinculado a la sesión de aprendizaje" - `week.session_indicators&.truncate(200) || "-"`
  - Escribir etiquetas directamente en español en el HTML
  - _Requirements: INT-019-3, INT-019-4_

- [ ] INT-019-BOLT-005: Poblar las filas 11-15 de la tabla
  - Fila 1.11: "Sesión de aprendizaje" - `week.learning_session || "-"`
  - Fila 1.12: "Fechas de desarrollo" - formatear con `I18n.l(week.start_date, format: :long)` y `I18n.l(week.end_date, format: :long)`
  - Fila 1.13: "Tipo de actividad" - usar case statement para traducir week_type (regular, recovery_process, recovery_evaluation)
  - Fila 1.14: "Horas de dedicación pedagógica" - calcular `(didactic_unit.total_hours / 16.0).round(1)`
  - Fila 1.15: "Docente responsable" - `teaching_assignment.display_formal_name`
  - Escribir etiquetas directamente en español en el HTML
  - _Requirements: INT-019-5, INT-019-6_

- [ ] INT-019-BOLT-006: Integrar el partial en la vista de sesión de aprendizaje
  - Modificar `app/views/app/learning_sessions/show.html.erb`
  - Actualizar la llamada a `section_block` para la Sección 1 (Información General)
  - Cambiar el parámetro `content` para usar `render("app/learning_sessions/learning_session_general_info", week: @week)`
  - Cambiar el parámetro `status` a `:approved` para que siempre se muestre (no depende del estado de la sesión)
  - Verificar que el partial se renderiza correctamente dentro del section_block
  - _Requirements: INT-019-1, INT-019-8_

