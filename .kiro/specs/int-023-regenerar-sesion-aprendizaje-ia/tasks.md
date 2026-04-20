# Implementation Plan

- [ ] INT-023-BOLT-001: Agregar ruta de regeneración en routes.rb
  - Abrir config/routes.rb
  - Localizar el bloque de learning_session routes
  - Agregar `post :regenerate` dentro del resource learning_session
  - Verificar que la ruta se genera correctamente con `bin/rails routes | grep regenerate`
  - _Requirements: INT-023-1_

- [ ] INT-023-BOLT-002: Implementar acción regenerate en controller
- [ ] 2.1 Agregar acción regenerate en LearningSessionsController
  - Abrir app/controllers/app/learning_sessions_controller.rb
  - Agregar método `regenerate` después de `create`
  - Implementar transacción para resetear learning_session status a generating
  - Resetear completed_at a nil
  - Usar update_all para resetear todas las sections (status: pending, content: nil, generated_at: nil, error_message: nil)
  - Enqueue LearningSessionGenerationJob.perform_later(@learning_session.id)
  - Redirect a app_course_week_learning_session_path(@course, @week)
  - _Requirements: INT-023-4, INT-023-5, INT-023-7_

- [ ] 2.2 Agregar regenerate a before_actions
  - Agregar :regenerate a before_action :set_learning_session
  - Agregar :regenerate a before_action :ensure_editable
  - _Requirements: INT-023-1, INT-023-4_

- [ ] INT-023-BOLT-003: Crear partial de header actions
- [ ] 3.1 Crear archivo _header_actions.html.erb
  - Crear app/views/app/learning_sessions/_header_actions.html.erb
  - Agregar comentario de documentación al inicio
  - Definir variable local section_regenerating verificando si existe alguna sección con status generating
  - _Requirements: INT-023-2, INT-023-6_

- [ ] 3.2 Implementar lógica de renderizado del botón
  - Agregar condicional: mostrar botón solo si !course.finished? && learning_session.completed? && learning_session.review_draft?
  - Usar button_to con método POST a regenerate_app_course_week_learning_session_path(course, week)
  - Aplicar button_classes(variant: :secondary, size: :sm)
  - Agregar disabled: section_regenerating
  - Agregar clases condicionales: opacity-50 cursor-not-allowed si section_regenerating
  - Agregar data: { turbo_confirm: "¿Estás seguro de que deseas regenerar toda la sesión de aprendizaje? Se perderá el contenido actual." } solo si no está section_regenerating
  - _Requirements: INT-023-1, INT-023-2, INT-023-3, INT-023-6_

- [ ] 3.3 Agregar ícono y texto del botón
  - Agregar SVG de refresh (circular arrows) con w-4 h-4 sm:mr-1.5
  - Agregar span con texto "Regenerar" directo en español (sin i18n) y clase hidden sm:inline
  - Copiar exactamente el mismo SVG path usado en app/views/app/syllabus/_header_actions.html.erb
  - _Requirements: INT-023-2_

- [ ] INT-023-BOLT-004: Integrar header actions en vista show
  - Abrir app/views/app/learning_sessions/show.html.erb
  - Localizar el div con clase "flex items-center justify-between h-9 mb-6"
  - Agregar render del partial header_actions después del link de "Volver al Sílabo"
  - Pasar locals: learning_session: @learning_session, course: @course, week: @week
  - _Requirements: INT-023-1_




