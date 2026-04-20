# Implementation Plan

- [ ] INT-022-BOLT-001: Extender LearningSessionGeneratorService para soportar generación de checklist
  - Agregar case `:checklist` en método `generate_content`
  - Implementar método privado `generate_checklist`
  - Obtener secciones previas (didactic_sequence y evaluation_activities)
  - Pasar contenido de secciones previas al prompt
  - _Requirements: INT-022-1, INT-022-11_

- [ ] INT-022-BOLT-002: Agregar método checklist en SyllabusServices::Prompts
  - Implementar método público `checklist(week, didactic_sequence_content:, evaluation_activities_content:)`
  - Incluir contexto del sílabo (indicadores, capacidades, contenido)
  - Incluir instrucciones para tabla de 3 columnas (CRITERIOS, SÍ, NO)
  - Instruir generar entre 5 y 12 criterios observables y verificables
  - Instruir usar verbos de acción observables
  - Incluir formato HTML con clases Tailwind
  - _Requirements: INT-022-1, INT-022-2, INT-022-3, INT-022-6, INT-022-8_

- [ ] INT-022-BOLT-003: Agregar método helper previous_sections_context en SyllabusServices::Prompts
  - Implementar método privado `previous_sections_context(didactic_sequence_content, evaluation_activities_content)`
  - Incluir secuencia didáctica en contexto si está disponible
  - Incluir actividades de evaluación en contexto si están disponibles
  - Agregar instrucciones de coherencia con secciones previas
  - _Requirements: INT-022-4, INT-022-5_

- [ ] INT-022-BOLT-004: Crear partial _checklist_section.html.erb
  - Crear archivo `app/views/app/learning_sessions/_checklist_section.html.erb`
  - Implementar estructura con card del design system
  - Agregar título "IV. LISTA DE COTEJO"
  - Implementar botón "Generar con IA" para sección pending
  - Implementar botón "Regenerar" para sección completed
  - Mostrar estado "generating" con spinner y mensaje
  - Mostrar estado "error" con badge de error
  - Renderizar contenido HTML con `html_safe` en estado completed
  - Agregar fecha de generación
  - Aplicar overflow-x-auto para responsive
  - _Requirements: INT-022-2, INT-022-10, INT-022-12_

- [ ] INT-022-BOLT-005: Extender partial _section.html.erb para incluir checklist
  - Agregar case `when "checklist"` en switch de section_type
  - Renderizar partial `checklist_section` con parámetros section, week, learning_session
  - _Requirements: INT-022-12_

- [ ] INT-022-BOLT-006: Escribir tests unitarios para SyllabusServices::Prompts#checklist
- [ ] 6.1 Test prompt incluye contexto del sílabo
  - Verificar que incluye learning_session, capacity_indicator, session_indicators
  - Verificar que incluye indicadores de logro de la unidad
  - _Requirements: INT-022-3_

- [ ] 6.2 Test prompt incluye contexto de secciones previas
  - Verificar que incluye contenido de secuencia didáctica cuando está disponible
  - Verificar que incluye contenido de actividades de evaluación cuando está disponible
  - _Requirements: INT-022-4, INT-022-5_

- [ ] 6.3 Test prompt incluye instrucciones de estructura de tabla
  - Verificar que incluye instrucciones para 3 columnas
  - Verificar que incluye instrucciones para criterios observables
  - _Requirements: INT-022-2, INT-022-6, INT-022-7_

- [ ] INT-022-BOLT-007: Escribir tests unitarios para LearningSessionGeneratorService#generate_checklist
- [ ] 7.1 Test generación exitosa de checklist
  - Mock de LlmClient.ask retornando tabla HTML
  - Verificar que retorna contenido HTML
  - _Requirements: INT-022-1_

- [ ] 7.2 Test incluye user_context en prompt
  - Verificar que user_context se pasa al prompt
  - _Requirements: INT-022-9_

- [ ] 7.3 Test incluye previous_content en regeneración
  - Verificar que previous_content se pasa al prompt
  - _Requirements: INT-022-9_

- [ ] INT-022-BOLT-008: Escribir tests de integración del flujo completo
- [ ] 8.1 Test generación completa incluye checklist
  - Crear learning_session con secciones previas
  - Ejecutar generación completa
  - Verificar que checklist se genera y marca como completed
  - _Requirements: INT-022-1, INT-022-11_

- [ ] 8.2 Test regeneración de checklist con comentarios
  - Crear checklist completed
  - Ejecutar regeneración con comentario
  - Verificar que se actualiza contenido
  - _Requirements: INT-022-9_

- [ ] 8.3 Test coherencia con secciones previas
  - Crear learning_session con secuencia didáctica y actividades de evaluación
  - Generar checklist
  - Verificar que prompt incluye contenido de secciones previas
  - _Requirements: INT-022-4, INT-022-5_
