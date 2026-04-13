# Design Document

## Overview

Este documento define el diseño UX/UI para la navegación y visualización de sesiones de aprendizaje en Aurora16. La solución propuesta integra las sesiones de aprendizaje dentro del flujo existente del syllabus, permitiendo a los docentes acceder, visualizar y gestionar el contenido detallado de cada semana del cronograma.

El diseño se enfoca en tres aspectos clave:
1. **Navegación clara** desde la vista del curso hacia el detalle de la sesión
2. **Estados visuales diferenciados** (pendiente, en desarrollo, aprobada)
3. **Estructura de contenido organizada** en cuatro secciones principales

La propuesta mantiene consistencia con el Design System Aurora16 (Neo-Academia Institucional) y la arquitectura de rutas existente en el namespace `App::`.

## Architecture

### Route Structure

La arquitectura de rutas propuesta sigue las convenciones RESTful de Rails y se integra naturalmente con la estructura existente:

```
/app/courses/:course_id/syllabus
└── /weeks/:week_id/learning_session
    ├── GET  show    (visualizar sesión)
    ├── GET  new     (formulario creación - futuro)
    ├── POST create  (crear sesión - futuro)
    └── PATCH update (actualizar sesión - futuro)
```

**Decisión de diseño**: Se usa `learning_session` (singular) como recurso anidado bajo `weeks` porque:
- Cada semana tiene exactamente una sesión de aprendizaje (relación 1:1)
- Mantiene consistencia con el patrón usado en `syllabus` (singular resource)
- La URL es semánticamente clara: "la sesión de aprendizaje de la semana X"

### Navigation Flow

```
Dashboard (/app)
└── Course Detail (/app/courses/:id)
    └── Syllabus (/app/courses/:id/syllabus)
        └── Weekly Schedule Section
            └── Week Card (click)
                └── Learning Session Detail (/app/courses/:id/weeks/:week_id/learning_session)
                    ├── Back to Syllabus
                    └── [Future: Generate with AI button]
```

### Data Model Consideration

Aunque este intent no incluye implementación de modelos, el diseño asume la existencia de una entidad `LearningSession` con:

```ruby
# Conceptual model (not implemented in this intent)
class LearningSession < ApplicationRecord
  belongs_to :syllabus_week

  enum :status, { pending: 0, in_development: 1, approved: 2 }

  # Content fields (JSONB or text)
  # - general_info
  # - didactic_sequence
  # - evaluation_activities
  # - checklist
end
```

## Components and Interfaces

### 1. Week Card Enhancement (Course View)

**Location**: `app/views/app/syllabus/_week_card.html.erb`

**Current State**: Las week cards muestran información básica de la semana (número, fechas, indicador de capacidad, contenido).

**Enhancement**: Agregar un indicador visual del estado de la sesión de aprendizaje y un botón de acceso.

**Visual Structure**:
```
┌─────────────────────────────────────────┐
│ Semana 1 • 15 - 21 Marzo               │
│                                         │
│ [Capacity Indicator]                    │
│ [Learning Session]                      │
│ [Content Description]                   │
│                                         │
│ ┌─────────────────────────────────────┐│
│ │ 📝 Sesión de Aprendizaje            ││ ← NEW
│ │ [Status Badge] [Ver detalle →]      ││
│ └─────────────────────────────────────┘│
└─────────────────────────────────────────┘
```

**Status Badges**:
- **Pendiente**: Badge gris con icono de reloj
  - Color: `neutral-100` background, `neutral-600` text
  - Texto: "Pendiente"
  - Acción: Botón deshabilitado o con mensaje "Próximamente"

- **En desarrollo**: Badge amarillo con icono de edición
  - Color: `warning-100` background, `warning-700` text
  - Texto: "En desarrollo"
  - Acción: Botón "Ver borrador" activo

- **Aprobada**: Badge verde con icono de check
  - Color: `success-100` background, `success-700` text
  - Texto: "Aprobada"
  - Acción: Botón "Ver sesión" activo

### 2. Learning Session Detail View

**Location**: `app/views/app/learning_sessions/show.html.erb` (new file)

**Layout Structure**:

```
┌──────────────────────────────────────────────────────────┐
│ Header                                                    │
│ ← Volver al Sílabo | Semana 1 - Sesión de Aprendizaje   │
│                                          [Status Badge]   │
└──────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────┐
│ Info Banner (when status = pending/in_development)       │
│ ⓘ Esta sesión está en desarrollo. El contenido puede    │
│   cambiar hasta su aprobación final.                     │
└──────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────┐
│ Main Content Card                                         │
│                                                           │
│ ┌─────────────────────────────────────────────────────┐ │
│ │ 1. Información General                              │ │
│ │ [Content or Placeholder]                            │ │
│ └─────────────────────────────────────────────────────┘ │
│                                                           │
│ ┌─────────────────────────────────────────────────────┐ │
│ │ 2. Secuencia Didáctica                              │ │
│ │ [Content or Placeholder]                            │ │
│ └─────────────────────────────────────────────────────┘ │
│                                                           │
│ ┌─────────────────────────────────────────────────────┐ │
│ │ 3. Actividades de Evaluación                        │ │
│ │ [Content or Placeholder]                            │ │
│ └─────────────────────────────────────────────────────┘ │
│                                                           │
│ ┌─────────────────────────────────────────────────────┐ │
│ │ 4. Lista de Cotejo                                  │ │
│ │ [Content or Placeholder]                            │ │
│ └─────────────────────────────────────────────────────┘ │
│                                                           │
└──────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────┐
│ Actions Footer (only when status = approved)              │
│                    [🤖 Generar con IA] [📄 Exportar Word]│
└──────────────────────────────────────────────────────────┘
```

### 3. Section Content Blocks

Cada sección de contenido sigue este patrón:

**When status = pending or in_development**:
```html
<div class="border border-neutral-200 rounded-lg p-6 bg-neutral-50">
  <h3 class="text-lg font-semibold text-neutral-900 mb-3">
    1. Información General
  </h3>
  <div class="bg-white border border-dashed border-neutral-300 rounded-lg p-8 text-center">
    <svg class="w-12 h-12 mx-auto mb-3 text-neutral-300">
      <!-- Icon: document or edit -->
    </svg>
    <p class="text-neutral-500 text-sm">
      Esta sección está en desarrollo
    </p>
  </div>
</div>
```

**When status = approved**:
```html
<div class="border border-neutral-200 rounded-lg p-6 bg-white">
  <h3 class="text-lg font-semibold text-neutral-900 mb-3">
    1. Información General
  </h3>
  <div class="prose prose-neutral max-w-none">
    [Rendered content from database]
  </div>
</div>
```

### 4. Summary Card in Course View

**Location**: Dentro de `_week_card.html.erb`, después del contenido de la semana

**When status = approved**:
```
┌─────────────────────────────────────────┐
│ 📝 Sesión de Aprendizaje                │
│                                         │
│ ✓ Aprobada                              │
│                                         │
│ "Introducción a los fundamentos de..." │
│ (first 80 chars of general_info)       │
│                                         │
│ [Ver sesión completa →]                 │
└─────────────────────────────────────────┘
```

**Design tokens**:
- Background: `bg-success-50`
- Border: `border-success-200`
- Text: `text-neutral-900` (title), `text-neutral-600` (excerpt)
- Button: `button_classes(variant: :outline, size: :sm)`

## Data Models

### Conceptual LearningSession Model

```ruby
# This model is NOT implemented in this intent
# It's documented here for future reference

class LearningSession < ApplicationRecord
  belongs_to :syllabus_week

  enum :status, {
    pending: 0,           # Not created yet
    in_development: 1,    # Being worked on
    approved: 2           # Finalized and approved
  }

  # Content stored as JSONB or text fields
  # Structure:
  # {
  #   general_info: {
  #     title: string,
  #     duration: string,
  #     learning_objective: text,
  #     materials: array
  #   },
  #   didactic_sequence: {
  #     introduction: text,
  #     development: text,
  #     closure: text,
  #     timing: hash
  #   },
  #   evaluation_activities: {
  #     formative: array,
  #     summative: array,
  #     instruments: array
  #   },
  #   checklist: {
  #     items: array of { criterion: string, indicator: string }
  #   }
  # }

  validates :syllabus_week_id, presence: true, uniqueness: true
  validates :status, presence: true

  scope :approved, -> { where(status: :approved) }
  scope :pending, -> { where(status: :pending) }
  scope :in_development, -> { where(status: :in_development) }

  def summary_text
    # Returns first 80 chars of general_info for summary card
  end
end
```

### Route Helpers

```ruby
# Generated route helpers (for reference)
app_course_week_learning_session_path(@course, @week)
# => /app/courses/123/weeks/456/learning_session

new_app_course_week_learning_session_path(@course, @week)
# => /app/courses/123/weeks/456/learning_session/new
```

## Error Handling

### Navigation Errors

**Scenario**: User tries to access a learning session that doesn't exist

**Handling**:
- Redirect to syllabus view
- Flash message: "La sesión de aprendizaje aún no ha sido creada"
- Color: `info` (cyan)

**Scenario**: User tries to access a week that doesn't belong to their course

**Handling**:
- Redirect to dashboard
- Flash message: "No tienes permiso para acceder a esta sesión"
- Color: `error` (red)

### State Errors

**Scenario**: Session status is inconsistent (e.g., approved but no content)

**Handling**:
- Display error banner in session detail view
- Message: "Hubo un problema al cargar el contenido. Por favor, contacta al soporte."
- Provide "Volver al sílabo" button

## Testing Strategy

### Visual Testing Checklist

Este intent se enfoca en UX/UI, por lo que el testing es principalmente visual:

1. **Navigation Flow**
   - [ ] Click en week card navega a learning session detail
   - [ ] Breadcrumb "Volver al Sílabo" funciona correctamente
   - [ ] URL pattern es consistente y legible

2. **Status Display**
   - [ ] Badge "Pendiente" se muestra correctamente (gris)
   - [ ] Badge "En desarrollo" se muestra correctamente (amarillo)
   - [ ] Badge "Aprobada" se muestra correctamente (verde)
   - [ ] Botón de acceso está deshabilitado cuando status = pending

3. **Content Layout**
   - [ ] Cuatro secciones se muestran en orden correcto
   - [ ] Placeholders se muestran cuando status != approved
   - [ ] Contenido real se muestra cuando status = approved
   - [ ] Spacing y jerarquía visual son consistentes con Design System

4. **Responsive Design**
   - [ ] Layout funciona en mobile (320px+)
   - [ ] Layout funciona en tablet (768px+)
   - [ ] Layout funciona en desktop (1024px+)
   - [ ] Cards y botones son touch-friendly en mobile

5. **Design System Compliance**
   - [ ] Colores usan tokens del Design System
   - [ ] Typography usa clases de Tailwind correctas
   - [ ] Spacing usa grid de 8px
   - [ ] Shadows usan Flat 2.0 style

### Future Functional Testing

Cuando se implemente la lógica de negocio:
- Unit tests para LearningSession model
- Controller tests para LearningSessionsController
- Integration tests para el flujo completo de navegación

## Dependencies

### Existing Dependencies (No changes needed)

- **Rails 8.1**: Framework base
- **Tailwind CSS 4.3**: Styling
- **Stimulus**: JavaScript interactions
- **Turbo**: Navigation and real-time updates
- **Design System helpers**: `button_classes`, `card_classes`, `badge_classes`

### New View Files Required

1. `app/views/app/learning_sessions/show.html.erb` - Main detail view
2. `app/views/app/learning_sessions/_section_block.html.erb` - Reusable section partial
3. `app/views/app/learning_sessions/_placeholder.html.erb` - Placeholder content
4. `app/views/app/syllabus/_learning_session_summary.html.erb` - Summary card for week

### Controller Stub Required

```ruby
# app/controllers/app/learning_sessions_controller.rb
module App
  class LearningSessionsController < BaseController
    before_action :set_course
    before_action :set_week
    before_action :set_learning_session, only: [:show]

    def show
      # Render learning session detail
      # Handle different status states
    end

    private

    def set_course
      @course = current_user.teaching_assignments.find(params[:course_id])
    end

    def set_week
      @week = @course.syllabus.syllabus_weeks.find(params[:week_id])
    end

    def set_learning_session
      @learning_session = @week.learning_session || LearningSession.new(status: :pending)
    end
  end
end
```

## Documentation Structure

### User-Facing Documentation

No se requiere documentación adicional para usuarios en este intent, ya que la navegación es intuitiva y auto-explicativa.

### Developer Documentation

Agregar a `docs/LEARNING_SESSIONS.md`:

```markdown
# Learning Sessions

## Overview
Learning sessions provide detailed lesson plans for each week of the syllabus.

## Navigation
- Access from week cards in syllabus view
- URL pattern: `/app/courses/:course_id/weeks/:week_id/learning_session`

## Status States
- **Pending**: Not created yet (placeholder shown)
- **In Development**: Being worked on (editable, draft content)
- **Approved**: Finalized (read-only, full content)

## Content Structure
1. Información General
2. Secuencia Didáctica
3. Actividades de Evaluación
4. Lista de Cotejo

## Future Features
- AI generation of session content
- Word document export
- Collaborative editing
```

## Implementation Phases

### Phase 1: Route and Controller Setup (BOLT-001 to BOLT-003)
- Add routes to `config/routes.rb`
- Create `LearningSessionsController` stub
- Add before_action filters for authorization

### Phase 2: Week Card Enhancement (BOLT-004 to BOLT-006)
- Modify `_week_card.html.erb` to include session status
- Add status badge component
- Add "Ver sesión" button with conditional logic

### Phase 3: Learning Session Detail View (BOLT-007 to BOLT-012)
- Create `show.html.erb` layout
- Create section block partials
- Create placeholder partials
- Add breadcrumb navigation
- Add status banner

### Phase 4: Summary Card (BOLT-013 to BOLT-014)
- Create summary card partial
- Integrate into week card when status = approved

### Phase 5: Styling and Polish (BOLT-015 to BOLT-016)
- Apply Design System tokens
- Ensure responsive behavior
- Add hover states and transitions

## Rationale for Key Decisions

### 1. Nested Route Under Weeks

**Decision**: Use `/weeks/:week_id/learning_session` instead of `/learning_sessions/:id`

**Rationale**:
- Semantic clarity: The URL structure reflects the data hierarchy
- Context preservation: The week_id in the URL provides context
- RESTful convention: Nested resources for 1:1 relationships
- Easier breadcrumb generation: Parent resources are in the URL path

### 2. Singular Resource (learning_session)

**Decision**: Use singular `learning_session` instead of plural `learning_sessions`

**Rationale**:
- Each week has exactly one session (1:1 relationship)
- Consistent with existing `syllabus` resource pattern
- Simpler route helpers (no need for :id parameter)
- Clearer intent: "the learning session" not "a learning session"

### 3. Three Status States

**Decision**: Use pending, in_development, approved (not just pending/completed)

**Rationale**:
- Provides clear visual feedback during the creation process
- Allows for draft/work-in-progress state before final approval
- Matches user mental model: "not started" → "working on it" → "done"
- Enables future features like auto-save drafts

### 4. Four Content Sections

**Decision**: Structure content into exactly four sections

**Rationale**:
- Based on pedagogical best practices for lesson planning
- Matches common structure in Peruvian technical education
- Provides clear organization without overwhelming the user
- Each section has a distinct purpose and content type

### 5. Placeholder vs Empty State

**Decision**: Show structured placeholders instead of generic "no content" message

**Rationale**:
- Communicates the expected structure even when empty
- Reduces cognitive load: users know what to expect
- Maintains visual consistency across all status states
- Provides better UX than blank sections

### 6. Summary Card in Week View

**Decision**: Show summary card only when status = approved

**Rationale**:
- Reduces visual clutter for pending/in-development sessions
- Provides quick access to completed content
- Encourages users to complete and approve sessions
- Maintains focus on the syllabus weekly schedule

### 7. Separate AI Generation Interface

**Decision**: Reference AI generation as future/separate feature

**Rationale**:
- This intent focuses only on UX/UI structure
- AI generation is a complex feature deserving its own design
- Keeps the viewing experience clean and focused
- Allows for iterative development: view first, generate later

### 8. No Inline Editing in Detail View

**Decision**: Detail view is read-only (no edit forms in this intent)

**Rationale**:
- Simplifies the initial UX/UI design
- Editing functionality can be added in a future intent
- Viewing and editing are distinct user goals
- Reduces scope and complexity for this intent

### 9. Design System Consistency

**Decision**: Use existing Aurora16 Design System components exclusively

**Rationale**:
- Maintains visual consistency across the application
- Reduces development time (no new components needed)
- Ensures accessibility compliance (Design System is WCAG compliant)
- Leverages existing user familiarity with UI patterns

### 10. Mobile-First Responsive Design

**Decision**: Design for mobile first, then scale up

**Rationale**:
- Many docentes access the system from mobile devices
- Ensures core functionality works on all screen sizes
- Follows modern web development best practices
- Tailwind CSS makes mobile-first approach natural
