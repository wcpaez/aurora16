# Implementation Plan

- [ ] INT-020-BOLT-001: Extender modelo SyllabusWeek con campos para secuencia didáctica
  - Crear migración para agregar campos: `didactic_sequence` (text), `didactic_sequence_status` (integer), `didactic_sequence_generated_at` (datetime), `didactic_sequence_edited_at` (datetime)
  - Agregar enum `didactic_sequence_status` con valores: pending (0), generating (1), completed (2), error (3)
  - Agregar scopes: `with_didactic_sequence`, `didactic_sequence_completed`
  - Agregar método `didactic_sequence_editable?` que valide si el sílabo es editable y no está generando
  - Ejecutar migración
  - _Requirements: INT-020-1, INT-020-9_

- [ ] INT-020-BOLT-002: Extender SyllabusServices::Prompts con método didactic_sequence
  - Abrir archivo `app/services/syllabus_services/prompts.rb`
  - Agregar método `didactic_sequence(week)` que construya el prompt base
  - Incluir contexto del sílabo: programa, módulo, unidad didáctica, capacidad, semana, indicadores
  - Incluir instrucciones para generar tabla HTML con 3 momentos y 4 columnas
  - Incluir instrucciones pedagógicas para INICIO (motivación, saberes previos, conflicto cognitivo)
  - Incluir instrucciones pedagógicas para PROCESO (construcción, desarrollo, acompañamiento)
  - Incluir instrucciones pedagógicas para CIERRE (reflexión, metacognición, síntesis)
  - Incluir formato de salida con tabla HTML usando clases de Tailwind CSS
  - _Requirements: INT-020-2, INT-020-3, INT-020-4, INT-020-5, INT-020-6_

- [ ] INT-020-BOLT-003: Crear servicio LearningSessionServices::Broadcaster
  - Crear directorio `app/services/learning_session_services/`
  - Crear archivo `broadcaster.rb`
  - Implementar método `initialize` que reciba week
  - Implementar método `didactic_sequence_generating` que broadcast estado generando
  - Implementar método `didactic_sequence_completed` que broadcast sección completada
  - Implementar método `didactic_sequence_error` que broadcast error
  - Implementar método privado `broadcast_replace` que use Turbo::StreamsChannel
  - _Requirements: INT-020-8, INT-020-9_

- [ ] INT-020-BOLT-004: Crear servicio LearningSessionServices::DidacticSequenceGenerator
  - Crear archivo `didactic_sequence_generator.rb` en `app/services/learning_session_services/`
  - Implementar método `initialize` que reciba week y user_context opcional
  - Implementar método `generate` que actualice status, genere contenido con LLM, actualice week y broadcast
  - Implementar método privado `generate_content` que construya prompt usando `@prompts.didactic_sequence(@week)` y llame al LLM
  - Usar `@prompts.with_context` para incluir user_context y previous_content si existen
  - Manejar errores y actualizar status a error si falla
  - _Requirements: INT-020-1, INT-020-6, INT-020-9_

- [ ] INT-020-BOLT-005: Crear job LearningSessionSectionGenerationJob
  - Crear archivo `app/jobs/learning_session_section_generation_job.rb`
  - Implementar método `perform` que reciba week_id, section_type y user_context opcional
  - Usar locale español con `I18n.with_locale(:es)`
  - Instanciar y ejecutar `LearningSessionServices::DidacticSequenceGenerator`
  - Manejar errores, actualizar status y capturar en Sentry
  - Configurar retry con backoff exponencial (3 intentos)
  - _Requirements: INT-020-1, INT-020-8, INT-020-9_

- [ ] INT-020-BOLT-006: Agregar rutas para learning sessions
  - Abrir archivo `config/routes.rb`
  - Dentro del namespace `app`, agregar rutas anidadas bajo `resources :courses`
  - Agregar `resources :weeks, only: [] do` con `resource :learning_session, only: [:show]`
  - Agregar rutas POST: `generate_didactic_sequence` y `regenerate_didactic_sequence`
  - _Requirements: INT-020-1_

- [ ] INT-020-BOLT-007: Crear controlador App::LearningSessionsController
  - Crear archivo `app/controllers/app/learning_sessions_controller.rb`
  - Heredar de `App::BaseController`
  - Agregar before_actions: `set_course`, `set_week`, `ensure_syllabus_editable` (solo para acciones de generación)
  - Implementar acción `show` que cargue syllabus y week
  - Implementar acción `generate_didactic_sequence` que actualice status y encole job
  - Implementar acción `regenerate_didactic_sequence` que reciba user_context, actualice status y encole job
  - Implementar métodos privados: `set_course`, `set_week`, `ensure_syllabus_editable`
  - Soportar formatos HTML y Turbo Stream
  - _Requirements: INT-020-1, INT-020-7, INT-020-8_

- [ ] INT-020-BOLT-008: Crear partials para estados de la sección
  - Crear directorio `app/views/app/learning_sessions/`
  - Crear archivo `_didactic_sequence_generating.html.erb` con spinner y mensaje "Generando secuencia didáctica..."
  - Crear archivo `_didactic_sequence_error.html.erb` con mensaje de error en español
  - Usar clases del Design System para styling consistente
  - _Requirements: INT-020-8, INT-020-10_

- [ ] INT-020-BOLT-009: Crear partial para sección de secuencia didáctica
  - Crear archivo `_didactic_sequence_section.html.erb`
  - Usar `card_classes` del Design System para el contenedor
  - Agregar encabezado "II. SECUENCIA DIDÁCTICA" con `text-lg font-semibold`
  - Agregar botones "Generar con IA" y "Regenerar" si el sílabo es editable
  - Usar `button_classes(variant: :ai)` para botón de generar
  - Usar `button_classes(variant: :outline)` para botón de regenerar
  - Mostrar estados: generating, error, completed, pending con mensajes en español directo
  - Renderizar tabla HTML con `html_safe` cuando esté completada
  - Agregar `overflow-x-auto` para scroll horizontal en mobile
  - _Requirements: INT-020-2, INT-020-8, INT-020-10_

- [ ] INT-020-BOLT-010: Crear modal de regeneración con comentario
  - Crear partial `_regeneration_modal.html.erb`
  - Agregar formulario con textarea para `user_context` con placeholder en español
  - Usar componentes del Design System (input_classes, button_classes)
  - Agregar botón de submit "Regenerar" que envíe POST a `regenerate_didactic_sequence`
  - Usar Turbo Frame para modal
  - _Requirements: INT-020-7_

- [ ] INT-020-BOLT-011: Crear vista principal de learning session
  - Crear archivo `show.html.erb`
  - Agregar estructura con `space-y-6` para separar secciones
  - Renderizar partial `learning_session_general_info` (ya existe de INT-019)
  - Agregar div con id `didactic_sequence_section` y renderizar partial `didactic_sequence_section`
  - Agregar `turbo_stream_from` para el sílabo
  - _Requirements: INT-020-10_

- [ ] INT-020-BOLT-012: Integrar con navegación existente
  - Modificar vista de sílabo para agregar link a learning session por semana
  - Agregar botón "Ver sesión" en cada fila del cronograma semanal
  - Usar `app_course_week_learning_session_path(@course, week)` como ruta
  - _Requirements: INT-020-10_

- [ ]* INT-020-BOLT-013: Escribir tests unitarios para SyllabusWeek
  - Crear spec para validar enum states
  - Crear spec para validar scopes
  - Crear spec para validar método `didactic_sequence_editable?`
  - _Requirements: INT-020-1_

- [ ]* INT-020-BOLT-014: Escribir tests unitarios para método didactic_sequence
  - Crear spec para validar que el prompt incluye todo el contexto requerido
  - Crear spec para validar formato del prompt
  - Crear spec para validar con diferentes datos de week
  - _Requirements: INT-020-6_

- [ ]* INT-020-BOLT-015: Escribir tests unitarios para DidacticSequenceGenerator
  - Crear spec para validar generación exitosa
  - Crear spec para validar manejo de errores
  - Crear spec para validar actualización de status
  - _Requirements: INT-020-1_

- [ ]* INT-020-BOLT-016: Escribir tests de integración para LearningSessionSectionGenerationJob
  - Crear spec para validar que el job se encola correctamente
  - Crear spec para validar procesamiento exitoso
  - Crear spec para validar manejo de errores
  - Crear spec para validar lógica de retry
  - _Requirements: INT-020-1_

- [ ]* INT-020-BOLT-017: Escribir tests de request para LearningSessionsController
  - Crear spec para acción show
  - Crear spec para acción generate_didactic_sequence
  - Crear spec para acción regenerate_didactic_sequence
  - Crear spec para validar autorización (solo owner puede generar)
  - Crear spec para validar check de editable
  - _Requirements: INT-020-1, INT-020-7_
