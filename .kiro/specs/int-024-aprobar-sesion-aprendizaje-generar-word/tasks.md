# Implementation Plan

- [ ] INT-024-BOLT-001: Agregar Active Storage attachment al modelo LearningSession
  - Agregar `has_one_attached :generated_document` al modelo LearningSession
  - Verificar que Active Storage esté instalado y configurado
  - _Requirements: INT-024-2, INT-024-3_

- [ ] INT-024-BOLT-002: Implementar método to_document_data en LearningSession
  - Crear método `to_document_data` que serialice todos los datos necesarios
  - Incluir información de organización, programa académico, unidad didáctica
  - Incluir información de oferta de curso, instructor, semana
  - Incluir las 4 secciones de la sesión con su contenido
  - Formatear fechas usando I18n.l con locale español
  - _Requirements: INT-024-7_

- [ ] INT-024-BOLT-003: Crear servicio LearningSessionServices::Broadcaster
  - Crear directorio `app/services/learning_session_services/`
  - Crear clase `Broadcaster` con método `initialize(learning_session)`
  - Implementar método `update_header_actions` para broadcast de Turbo Stream
  - Implementar método `toast(message, variant:)` para notificaciones
  - _Requirements: INT-024-6_

- [ ] INT-024-BOLT-004: Crear job GenerateLearningSessionDocumentJob
  - Crear archivo `app/jobs/generate_learning_session_document_job.rb`
  - Implementar método `perform(learning_session_id)`
  - Implementar método privado `resolve_template(academic_program, organization)`
  - Resolver plantilla con prioridad: Academic Program → Organization
  - Crear archivos temporales para template, data y output
  - Serializar datos a JSON usando `to_document_data`
  - Llamar script Python con Open3.capture3
  - Adjuntar documento generado con Active Storage
  - Broadcast de actualizaciones vía Broadcaster
  - Limpiar archivos temporales en bloque ensure
  - Manejar errores y logging
  - _Requirements: INT-024-2, INT-024-5, INT-024-6_

- [ ] INT-024-BOLT-005: Agregar acciones finalize y download_document al controlador
- [ ] 5.1 Agregar acción finalize a LearningSessionsController
  - Validar que existe plantilla (Academic Program o Organization)
  - Validar que learning_session está en estado completed y draft
  - Llamar a `learning_session.finalize!`
  - Encolar GenerateLearningSessionDocumentJob
  - Responder con redirect y turbo_stream
  - Manejar errores con mensajes apropiados
  - _Requirements: INT-024-1, INT-024-2, INT-024-4, INT-024-5_

- [ ] 5.2 Agregar acción download_document a LearningSessionsController
  - Validar que generated_document está attached
  - Redirigir a rails_blob_path con disposition attachment
  - Manejar caso cuando documento no existe
  - _Requirements: INT-024-3_

- [ ] 5.3 Actualizar before_action filters
  - Agregar :finalize y :download_document a set_learning_session
  - Mantener :regenerate, :regenerate_section, :update_section en ensure_editable
  - _Requirements: INT-024-1, INT-024-8_

- [ ] INT-024-BOLT-006: Agregar rutas para finalize y download_document
  - Agregar ruta POST para finalize en learning_session resource
  - Agregar ruta GET para download_document en learning_session resource
  - Verificar que las rutas sigan el patrón de sílabo
  - _Requirements: INT-024-8_

- [ ] INT-024-BOLT-007: Crear partial header_actions para learning sessions
  - Crear archivo `app/views/app/learning_sessions/_header_actions.html.erb`
  - Agregar lógica condicional para mostrar botones según estado
  - Mostrar botón Download Word cuando finalized y documento attached
  - Mostrar botón "Generando documento..." cuando finalized sin documento
  - Mostrar botones Regenerar y Aprobar cuando draft + completed + curso activo
  - Mostrar solo botón Regenerar cuando failed + curso activo
  - Deshabilitar botones cuando hay sección regenerando
  - Usar design system helpers (button_classes)
  - Agregar id="learning_session_header_actions" para Turbo Stream target
  - _Requirements: INT-024-1, INT-024-3, INT-024-4_

- [ ] INT-024-BOLT-008: Crear partial finalize_modal para learning sessions
  - Crear archivo `app/views/app/learning_sessions/_finalize_modal.html.erb`
  - Crear modal con id="finalize-learning-session-modal"
  - Agregar título "Aprobar Sesión de Aprendizaje"
  - Listar consecuencias de la aprobación (no editable, genera Word, finalizada)
  - Agregar botones Cancelar y Aprobar
  - Usar design system helpers para estilos
  - _Requirements: INT-024-1_

- [ ] INT-024-BOLT-009: Actualizar vista show de learning session
  - Actualizar `app/views/app/learning_sessions/show.html.erb`
  - Reemplazar render de header_actions con nuevo partial
  - Agregar render de finalize_modal al final
  - Agregar div con id="learning_session_toast" para notificaciones
  - Pasar variables correctas a los partials (learning_session, course, week)
  - _Requirements: INT-024-1, INT-024-3, INT-024-6_

- [ ] INT-024-BOLT-010: Crear script Python para generación de documento
  - Crear archivo `lib/python/generate_learning_session_document.py`
  - Implementar función principal que recibe template_path, data_path, output_path
  - Cargar plantilla Word usando python-docx
  - Cargar datos JSON
  - Reemplazar placeholders en la plantilla con datos de la sesión
  - Manejar las 4 secciones de learning session
  - Formatear contenido apropiadamente
  - Guardar documento de salida
  - Manejar errores y logging
  - _Requirements: INT-024-2, INT-024-7_
