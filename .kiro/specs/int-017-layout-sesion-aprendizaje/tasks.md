# Implementation Plan

- [x] INT-017-BOLT-001: Configurar rutas para learning sessions
  - Agregar nested resource `learning_session` bajo `weeks` en namespace `app`
  - Definir ruta singular (singular resource pattern)
  - Verificar que las rutas generadas sean correctas con `bin/rails routes | grep learning_session`
  - _Requirements: INT-017-2, INT-017-5_

- [x] INT-017-BOLT-002: Crear controller stub para LearningSessionsController
  - Crear archivo `app/controllers/app/learning_sessions_controller.rb`
  - Heredar de `App::BaseController`
  - Implementar `before_action` filters: `set_course`, `set_week`, `set_learning_session`
  - Implementar acción `show` con manejo básico de estados
  - _Requirements: INT-017-2, INT-017-5_

- [x] INT-017-BOLT-003: Agregar método helper para determinar estado de learning session
  - Agregar método `learning_session_status` en `SyllabusWeek` model
  - Retornar `:pending` por defecto (ya que el modelo LearningSession no existe aún)
  - Documentar que este método será reemplazado cuando se implemente el modelo real
  - _Requirements: INT-017-1_

- [x] INT-017-BOLT-004: Crear partial para status badge de learning session
  - Crear `app/views/app/learning_sessions/_status_badge.html.erb`
  - Implementar tres variantes: pending (gris), in_development (amarillo), approved (verde)
  - Usar `badge_classes` del Design System
  - Incluir iconos SVG apropiados para cada estado
  - _Requirements: INT-017-1_

- [x] INT-017-BOLT-005: Modificar week card para incluir indicador de learning session
  - Editar `app/views/app/syllabus/_week_card.html.erb`
  - Agregar sección "Sesión de Aprendizaje" después del contenido de la semana
  - Mostrar status badge usando el partial creado
  - Agregar botón "Ver sesión" con lógica condicional según estado
  - Aplicar estilos del Design System (bg-neutral-50, border-neutral-200)
  - _Requirements: INT-017-1, INT-017-2_

- [x] INT-017-BOLT-006: Crear summary card para sesiones aprobadas
  - Crear `app/views/app/learning_sessions/_summary_card.html.erb`
  - Mostrar título, badge de aprobación, y excerpt del contenido
  - Usar colores success del Design System (bg-success-50, border-success-200)
  - Incluir botón "Ver sesión completa" con icono de flecha
  - Integrar en `_week_card.html.erb` solo cuando status = approved
  - _Requirements: INT-017-6_

- [ ] INT-017-BOLT-007: Crear layout base para learning session detail view
  - Crear `app/views/app/learning_sessions/show.html.erb`
  - Implementar estructura: header, info banner, main content card, actions footer
  - Agregar breadcrumb navigation con link "Volver al Sílabo"
  - Mostrar título "Semana X - Sesión de Aprendizaje"
  - Incluir status badge en header
  - _Requirements: INT-017-2, INT-017-3_

- [ ] INT-017-BOLT-008: Crear partial para info banner de estado
  - Crear `app/views/app/learning_sessions/_status_banner.html.erb`
  - Mostrar banner informativo cuando status = pending o in_development
  - Usar colores info del Design System (bg-info-50, border-info-200)
  - Incluir icono de información y texto descriptivo
  - Ocultar cuando status = approved
  - _Requirements: INT-017-3_

- [ ] INT-017-BOLT-009: Crear partial para bloques de sección de contenido
  - Crear `app/views/app/learning_sessions/_section_block.html.erb`
  - Aceptar parámetros: title, content, status
  - Implementar dos variantes: placeholder (cuando no hay contenido) y content (cuando hay contenido)
  - Usar card_classes del Design System
  - Aplicar jerarquía visual con typography tokens
  - _Requirements: INT-017-3_

- [ ] INT-017-BOLT-010: Crear partial para placeholder de contenido
  - Crear `app/views/app/learning_sessions/_content_placeholder.html.erb`
  - Mostrar icono SVG centrado (documento o edición)
  - Incluir texto "Esta sección está en desarrollo"
  - Usar bg-white, border-dashed, border-neutral-300
  - Aplicar padding y spacing del grid de 8px
  - _Requirements: INT-017-3_

- [ ] INT-017-BOLT-011: Implementar las cuatro secciones de contenido en show view
  - Agregar sección "1. Información General" usando section_block partial
  - Agregar sección "2. Secuencia Didáctica" usando section_block partial
  - Agregar sección "3. Actividades de Evaluación" usando section_block partial
  - Agregar sección "4. Lista de Cotejo" usando section_block partial
  - Aplicar spacing vertical consistente (space-y-6)
  - _Requirements: INT-017-3_

- [ ] INT-017-BOLT-012: Agregar actions footer con referencias a funcionalidades futuras
  - Crear `app/views/app/learning_sessions/_actions_footer.html.erb`
  - Incluir botones deshabilitados: "Generar con IA" y "Exportar Word"
  - Agregar tooltips explicando que son funcionalidades futuras
  - Mostrar solo cuando status = approved
  - Usar button_classes del Design System con variant disabled
  - _Requirements: INT-017-4_

- [ ] INT-017-BOLT-013: Agregar estilos responsive para mobile
  - Verificar que week card funciona en mobile (320px+)
  - Verificar que learning session detail funciona en mobile
  - Ajustar padding y font sizes para pantallas pequeñas
  - Asegurar que botones son touch-friendly (min 44px height)
  - Usar clases responsive de Tailwind (sm:, md:, lg:)
  - _Requirements: INT-017-1, INT-017-3_

- [ ] INT-017-BOLT-014: Agregar transiciones y hover states
  - Aplicar transition-colors a botones y links
  - Agregar hover:shadow-md a cards interactivas
  - Implementar hover:border-neutral-300 en week cards
  - Usar duration-200 para transiciones rápidas
  - Verificar que las animaciones respetan prefers-reduced-motion
  - _Requirements: INT-017-1, INT-017-2_
