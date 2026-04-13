# Requirements Document

## Introduction

Este documento define los requisitos para el diseño UX/UI del layout y navegación de las sesiones de aprendizaje en Aurora16. El objetivo es establecer una experiencia de usuario clara y consistente para que los docentes puedan acceder, visualizar y gestionar las sesiones de aprendizaje asociadas a cada semana del syllabus de un curso. Este intent se enfoca exclusivamente en la definición de la interfaz visual, navegación y estados de presentación, sin incluir la lógica de negocio, generación con AI o exportación a documentos.

## Glossary

- **Aurora16**: Sistema de gestión curricular y planificación académica
- **Syllabus**: Documento estructurado que contiene el plan de un curso
- **Syllabus Week**: Semana del cronograma del syllabus (1-18 semanas)
- **Learning Session**: Sesión de aprendizaje asociada a una semana específica del syllabus
- **Course View**: Vista principal del curso en /app/courses/:id
- **Session Detail View**: Vista detallada de una sesión de aprendizaje específica
- **Session Status**: Estado de la sesión (pendiente, en desarrollo, aprobada)
- **Docente**: Usuario con rol de profesor que gestiona cursos
- **Design System**: Sistema de diseño Aurora16 (Neo-Academia Institucional)
- **Placeholder**: Elemento visual que indica contenido pendiente o en desarrollo
- **Summary Card**: Tarjeta resumen que muestra información condensada de una sesión

## Requirements

### Requirement INT-017-1

**User Story:** Como docente, quiero ver claramente el estado de cada sesión de aprendizaje en la vista del curso, para saber cuáles están pendientes, en desarrollo o aprobadas.

#### Acceptance Criteria

1. WHEN THE Docente accesses THE Course View, THE Aurora16 SHALL display a visual indicator for each Syllabus Week showing the Learning Session Status
2. WHERE THE Learning Session Status is "pendiente", THE Aurora16 SHALL display a Placeholder with text indicating the session has not been created
3. WHERE THE Learning Session Status is "en desarrollo", THE Aurora16 SHALL display a Placeholder with text and visual styling indicating work in progress
4. WHERE THE Learning Session Status is "aprobada", THE Aurora16 SHALL display a Summary Card with key information from the approved session
5. THE Aurora16 SHALL use Design System colors and components to differentiate between the three Session Status states

### Requirement INT-017-2

**User Story:** Como docente, quiero navegar desde la vista del curso hacia el detalle de una sesión de aprendizaje, para poder revisar o trabajar en su contenido.

#### Acceptance Criteria

1. WHEN THE Docente views a Syllabus Week in THE Course View, THE Aurora16 SHALL provide a clickable element to access the Learning Session
2. WHEN THE Docente clicks on the session access element, THE Aurora16 SHALL navigate to the Session Detail View
3. THE Aurora16 SHALL use a consistent URL pattern for accessing Learning Session details
4. THE Aurora16 SHALL maintain breadcrumb navigation showing the path from Course View to Session Detail View
5. WHEN THE Docente is in THE Session Detail View, THE Aurora16 SHALL provide a clear way to return to the Course View

### Requirement INT-017-3

**User Story:** Como docente, quiero ver una estructura clara y organizada en la página de detalle de la sesión de aprendizaje, para entender fácilmente su contenido y secciones.

#### Acceptance Criteria

1. THE Session Detail View SHALL display four main content sections: Información General, Secuencia Didáctica, Actividades de Evaluación, and Lista de Cotejo
2. THE Aurora16 SHALL present each content section with a clear visual hierarchy using Design System typography and spacing
3. WHEN THE Learning Session Status is "pendiente" or "en desarrollo", THE Aurora16 SHALL display Placeholder content for each section
4. WHEN THE Learning Session Status is "aprobada", THE Aurora16 SHALL display the actual content for each section
5. THE Aurora16 SHALL use Design System cards and layout components to structure the Session Detail View

### Requirement INT-017-4

**User Story:** Como docente, quiero entender visualmente que la generación con AI y exportación a Word son funcionalidades separadas, para no confundirlas con la visualización de la sesión.

#### Acceptance Criteria

1. THE Session Detail View SHALL include a visual reference indicating that AI generation occurs in a separate interface
2. THE Session Detail View SHALL include a visual reference indicating that Word export occurs in a separate interface
3. THE Aurora16 SHALL use Design System components to clearly separate viewing functionality from generation and export actions
4. THE Aurora16 SHALL not include AI generation controls within the Session Detail View layout
5. THE Aurora16 SHALL not include Word export controls within the Session Detail View layout

### Requirement INT-017-5

**User Story:** Como docente, quiero que la navegación y rutas de las sesiones de aprendizaje sean consistentes con la estructura actual de la aplicación, para tener una experiencia coherente.

#### Acceptance Criteria

1. THE Aurora16 SHALL use the base route pattern /app/courses/:id for the Course View
2. THE Aurora16 SHALL use a nested route pattern for accessing Learning Session details
3. THE Aurora16 SHALL maintain consistency with existing route naming conventions in the App namespace
4. THE Aurora16 SHALL ensure that route parameters clearly identify the course and week being accessed
5. THE Aurora16 SHALL follow Rails RESTful routing conventions for Learning Session resources

### Requirement INT-017-6

**User Story:** Como docente, quiero ver información resumida de las sesiones aprobadas directamente en la vista del curso, para tener una visión general rápida sin entrar al detalle.

#### Acceptance Criteria

1. WHEN THE Learning Session Status is "aprobada", THE Aurora16 SHALL display a Summary Card in the Course View
2. THE Summary Card SHALL include the session title or learning objective
3. THE Summary Card SHALL include a visual indicator of the approved status
4. THE Summary Card SHALL provide a clear call-to-action to view the full Session Detail View
5. THE Aurora16 SHALL use Design System card components with appropriate spacing and styling for Summary Cards
