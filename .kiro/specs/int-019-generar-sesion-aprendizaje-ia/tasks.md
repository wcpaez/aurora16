# Implementation Plan

- [ ] INT-019-BOLT-001: Crear modelos y migraciones para Learning Session
  - Crear migración para tabla learning_sessions
  - Crear migración para tabla learning_session_sections
  - Crear modelo LearningSession con relaciones, enums y validaciones
  - Crear modelo LearningSessionSection con relaciones, enums y validaciones
  - Agregar índice único en learning_sessions.syllabus_week_id
  - Agregar índice único compuesto en learning_session_sections (learning_session_id, section_type)
  - _Requirements: INT-019-9_

- [ ] INT-019-BOLT-002: Agregar traducciones i18n para Learning Session
  - Agregar traducciones de section_types en es.yml
  - Agregar traducciones de status en es.yml
  - Agregar mensajes de error y éxito en es.yml
  - Agregar labels de UI en es.yml
  - _Requirements: INT-019-4_

- [ ] INT-019-BOLT-003: Implementar LearningSessionGeneratorService
  - Crear servicio con constante SECTIONS definiendo las 6 secciones
  - Implementar método build_context_data para obtener datos desde SyllabusWeek, Syllabus, TeachingAssignment
  - Implementar método build_prompt con template genérico y datos dinámicos
  - Implementar método section_specific_prompt para cada tipo de sección
  - Implementar método generate_section para generar una sección individual
  - Implementar método generate_all_sections para generar todas las secciones secuencialmente
  - Implementar método parse_response para parsear respuesta del LLM
  - Implementar método broadcast_section_update para Turbo Streams
  - Agregar manejo de errores con rescue y actualización de status
  - _Requirements: INT-019-2, INT-019-3, INT-019-7_

- [ ] INT-019-BOLT-004: Implementar background jobs para generación
- [ ] 4.1 Crear LearningSessionGenerationJob
  - Implementar perform method que llama a LearningSessionGeneratorService
  - Actualizar learning_session con generation_duration_seconds y llm_model
  - Agregar manejo de errores y actualización de status a failed
  - _Requirements: INT-019-2_

- [ ] 4.2 Crear LearningSessionSectionRegenerationJob
  - Implementar perform method para regenerar una sección específica
  - Pasar user_context al servicio
  - Agregar manejo de errores
  - _Requirements: INT-019-5_

- [ ] INT-019-BOLT-005: Crear rutas para Learning Session
  - Agregar namespace resources :weeks con resource :learning_session
  - Agregar ruta show para /weeks/:week_id/learning_session
  - Agregar ruta post :regenerate
  - Agregar ruta post 'sections/:id/regenerate'
  - _Requirements: INT-019-1_

- [ ] INT-019-BOLT-006: Implementar App::LearningSessionsController
  - Crear controller heredando de App::BaseController
  - Implementar before_actions: set_week, set_course, load_active_courses, set_learning_session, ensure_learning_session_editable
  - Implementar acción show que crea learning_session si no existe y enqueue job
  - Implementar método create_section_placeholders
  - Implementar acción regenerate para regenerar toda la sesión
  - Implementar acción regenerate_section para regenerar una sección específica
  - Agregar strong parameters si es necesario
  - _Requirements: INT-019-1, INT-019-2, INT-019-5_

- [ ] INT-019-BOLT-007: Crear vistas para Learning Session
- [ ] 7.1 Crear vista show.html.erb
  - Implementar layout similar a syllabus show
  - Agregar turbo_stream_from para subscripción a updates
  - Renderizar secciones ordenadas
  - Agregar botón de regenerar sesión completa si editable
  - _Requirements: INT-019-4_

- [ ] 7.2 Crear partial _section.html.erb
  - Implementar card con section_type label
  - Mostrar estados: pending, generating, completed, error
  - Agregar botón "Regenerar" si completed y editable
  - Mostrar contenido con simple_format
  - Usar design system components (card_classes, button_classes)
  - _Requirements: INT-019-4, INT-019-5_

- [ ] 7.3 Crear partial _loading_state.html.erb
  - Implementar spinner con mensaje "Generando..."
  - Usar clases de Tailwind para animación
  - _Requirements: INT-019-4_

- [ ] 7.4 Crear partial _regenerate_modal.html.erb
  - Implementar modal con textarea para instrucciones
  - Agregar botón submit y cancel
  - Usar design system modal components
  - _Requirements: INT-019-5_

- [ ] INT-019-BOLT-008: Actualizar week card con botón de generación
  - Modificar partial del week card en syllabus show view
  - Agregar condicional: si no existe learning_session, mostrar botón "Generar Sesión de Aprendizaje"
  - Aplicar button_classes(variant: :ai) con ai-glow effect
  - Agregar ícono sparkles
  - Si existe learning_session, mostrar botón "Ver Sesión de Aprendizaje" con variant outline
  - Reemplazar textos estáticos actuales ("Sesión de Aprendizaje", "En desarrollo", "Ver sesión")
  - _Requirements: INT-019-1_

- [ ] INT-019-BOLT-009: Implementar Turbo Streams broadcasts
  - Configurar broadcast en LearningSessionGeneratorService.broadcast_section_update
  - Usar Turbo::StreamsChannel.broadcast_replace_to con target dinámico
  - Configurar turbo_stream_from en vista show
  - Probar updates en tiempo real durante generación
  - _Requirements: INT-019-6_

- [ ] INT-019-BOLT-010: Agregar delegations y métodos helper en modelos
  - Agregar delegate :syllabus en LearningSession
  - Agregar delegate :teaching_assignment, :organization, :didactic_unit, :course_offering en LearningSession
  - Implementar método editable? en LearningSession
  - Implementar método to_context_data en LearningSession
  - _Requirements: INT-019-7, INT-019-8_

- [ ] INT-019-BOLT-011: Ejecutar migraciones y verificar schema
  - Ejecutar bin/rails db:migrate
  - Verificar que las tablas se crearon correctamente
  - Verificar índices únicos
  - Verificar foreign keys
  - _Requirements: INT-019-9_

- [ ]* INT-019-BOLT-012: Escribir tests unitarios para modelos
  - Test de validaciones en LearningSession
  - Test de validaciones en LearningSessionSection
  - Test de relaciones
  - Test de enums
  - Test de scopes
  - Test de método editable?
  - Test de método to_context_data
  - _Requirements: INT-019-9_

- [ ]* INT-019-BOLT-013: Escribir tests para LearningSessionGeneratorService
  - Test de build_context_data
  - Test de build_prompt con diferentes section_types
  - Test de section_specific_prompt para cada tipo
  - Test de generate_section con éxito
  - Test de generate_section con error
  - Test de generate_all_sections
  - Mock de LLM service
  - _Requirements: INT-019-2, INT-019-3, INT-019-7_

- [ ]* INT-019-BOLT-014: Escribir tests de integración para controller
  - Test de show action creando nueva learning_session
  - Test de show action con learning_session existente
  - Test de regenerate action
  - Test de regenerate_section action con user_context
  - Test de authorization (usuario debe ser dueño del teaching_assignment)
  - Test de ensure_learning_session_editable
  - _Requirements: INT-019-1, INT-019-2, INT-019-5, INT-019-8_

- [ ]* INT-019-BOLT-015: Escribir tests de sistema para flujo completo
  - Test de usuario hace clic en "Generar Sesión de Aprendizaje"
  - Test de usuario ve secciones generándose en tiempo real
  - Test de usuario regenera una sección específica
  - Test de usuario ve contenido actualizado sin reload
  - Test de botón no aparece si learning_session ya existe
  - _Requirements: INT-019-1, INT-019-4, INT-019-5, INT-019-6_

- [ ]* INT-019-BOLT-016: Documentar prompt genérico y estructura de datos
  - Crear documento con template de prompt genérico
  - Documentar variables de contexto disponibles
  - Documentar estructura esperada de respuesta LLM para cada sección
  - Agregar ejemplos de prompts específicos por sección
  - Documentar cómo agregar nuevas secciones en el futuro
  - _Requirements: INT-019-3, INT-019-7_
