# Implementation Plan

- [X] INT-021-BOLT-001: Extender SyllabusServices::Prompts con método evaluation_activities
  - Agregar método público `evaluation_activities(week)` en `app/services/syllabus_services/prompts.rb`
  - Incluir contexto completo del sílabo: programa, módulo, unidad didáctica, capacidad, semana
  - Incluir campos específicos de la semana: capacity_indicator, session_indicators, content_description, evaluation_instrument
  - Incluir indicadores de logro de la unidad usando método helper `indicators_with_contents`
  - Instruir al LLM para generar tabla HTML con 5 columnas: INDICADOR DE LOGRO, TÉCNICAS, INSTRUMENTOS, PESO/PORCENTAJE, MOMENTO
  - Instruir al LLM para generar entre 2 y 5 actividades de evaluación
  - Instruir al LLM para que los porcentajes sumen 100%
  - Instruir al LLM para usar momentos: INICIO, PROCESO, CIERRE
  - Incluir formato de salida HTML con clases Tailwind CSS (border-neutral-300, px-3 py-2, bg-neutral-100)
  - Usar tono pedagógico, claro y operativo
  - _Requirements: INT-021-1, INT-021-2, INT-021-3, INT-021-4, INT-021-5, INT-021-6, INT-021-7, INT-021-8_

- [X] INT-021-BOLT-002: Extender LearningSessionGeneratorService para soportar evaluation_activities
  - Agregar case `:evaluation_activities` en método `generate_content` de `app/services/learning_session_generator_service.rb`
  - Crear método privado `generate_evaluation_activities(user_context: nil, previous_content: nil)`
  - Obtener base_prompt usando `@prompts.evaluation_activities(@week)`
  - Obtener effective_user_context desde parámetro o desde `@learning_session.user_context`
  - Construir prompt final usando `@prompts.with_context` con base_prompt, user_context y previous_content
  - Llamar a `SyllabusServices::LlmClient.ask(prompt)` para obtener contenido generado
  - Retornar contenido generado
  - _Requirements: INT-021-1, INT-021-9, INT-021-11_

- [X] INT-021-BOLT-003: Crear partial para renderizar sección de actividades de evaluación
  - Crear archivo `app/views/app/learning_sessions/_evaluation_activities_section.html.erb`
  - Usar card_classes del design system con padding :md
  - Agregar encabezado "III. ACTIVIDADES DE EVALUACIÓN" con text-lg font-semibold
  - Agregar botón "Generar con IA" (variant: :ai) cuando section.pending? o content.blank?
  - Agregar botón "Regenerar" (variant: :outline) cuando section tiene contenido
  - Mostrar spinner con mensaje "Generando actividades de evaluación..." cuando section.generating?
  - Mostrar badge de error con error_message cuando section.error?
  - Renderizar section.content con html_safe dentro de div con overflow-x-auto cuando section.completed?
  - Mostrar mensaje "Esta sección aún no ha sido generada..." cuando section.pending? y content.blank?
  - Mostrar timestamp de generación cuando section.generated_at presente
  - Aplicar responsive design con overflow-x-auto para scroll horizontal en mobile
  - _Requirements: INT-021-2, INT-021-10, INT-021-12_

- [X] INT-021-BOLT-004: Extender partial _section.html.erb para incluir evaluation_activities
  - Modificar archivo `app/views/app/learning_sessions/_section.html.erb`
  - Agregar case `when "evaluation_activities"` en el switch de section_type
  - Renderizar partial `app/learning_sessions/evaluation_activities_section` con locals: section, week, learning_session
  - Mantener estructura consistente con otros cases (didactic_sequence, checklist)
  - _Requirements: INT-021-12_

- [X] INT-021-BOLT-005: Agregar tests unitarios para SyllabusServices::Prompts#evaluation_activities
  - Crear tests en `spec/services/syllabus_services/prompts_spec.rb`
  - Test: prompt incluye contexto de la semana (learning_session, capacity_indicator, session_indicators)
  - Test: prompt incluye evaluation_instrument de la semana
  - Test: prompt incluye instrucciones de estructura de tabla con 5 columnas
  - Test: prompt incluye indicadores de logro de la unidad
  - Test: prompt incluye instrucciones de porcentajes que suman 100%
  - Test: prompt incluye instrucciones de momentos (INICIO, PROCESO, CIERRE)
  - _Requirements: INT-021-8_

- [X] INT-021-BOLT-006: Agregar tests unitarios para LearningSessionGeneratorService#generate_evaluation_activities
  - Crear tests en `spec/services/learning_session_generator_service_spec.rb`
  - Test: método genera contenido de actividades de evaluación exitosamente
  - Test: método incluye user_context en el prompt cuando se proporciona
  - Test: método incluye previous_content en el prompt cuando se proporciona (regeneración)
  - Test: método llama a SyllabusServices::LlmClient.ask con prompt correcto
  - Test: método retorna contenido HTML generado
  - _Requirements: INT-021-9, INT-021-11_

- [ ] INT-021-BOLT-007: Agregar tests de integración para generación completa
  - Crear tests en `spec/services/learning_session_generator_service_spec.rb`
  - Test: flujo completo de generación incluye sección evaluation_activities
  - Test: sección evaluation_activities se marca como completed después de generación exitosa
  - Test: sección evaluation_activities contiene tabla HTML en content
  - Test: regeneración de sección evaluation_activities funciona correctamente
  - Test: regeneración incluye user_context en el prompt
  - _Requirements: INT-021-1, INT-021-9, INT-021-10_

- [ ] INT-021-BOLT-008: Agregar tests de request para generación de sección
  - Crear tests en `spec/requests/app/learning_sessions_spec.rb`
  - Test: POST generate_section con section_type: evaluation_activities enqueue job correctamente
  - Test: solo docente propietario puede generar sección (authorization)
  - Test: solo learning sessions en estado draft permiten generación (editable check)
  - Test: regeneración de sección funciona correctamente
  - _Requirements: INT-021-1, INT-021-10_
