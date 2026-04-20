# Design Document

## Overview

Esta funcionalidad agrega la capacidad de regenerar completamente una sesión de aprendizaje con IA, siguiendo el mismo patrón visual y de interacción ya establecido en la regeneración de sílabos. La implementación reutiliza componentes existentes y mantiene consistencia en la experiencia de usuario.

### Key Design Decisions

1. **Reutilización de patrón existente**: Seguir exactamente el mismo patrón de regeneración implementado en `app/views/app/syllabus/_header_actions.html.erb`
2. **Ubicación consistente**: Colocar el botón en el mismo lugar relativo (header actions, parte superior derecha)
3. **Transaccionalidad**: Usar transacciones de base de datos para garantizar consistencia
4. **Background processing**: Reutilizar `LearningSessionGenerationJob` existente
5. **Real-time updates**: Usar Turbo Streams para actualizar el estado en tiempo real

## Architecture

### Component Diagram

```
┌─────────────────────────────────────────────────────────────┐
│ app/views/app/learning_sessions/show.html.erb               │
│                                                             │
│  ┌───────────────────────────────────────────────────────┐ │
│  │ Header Actions Area (nuevo partial)                   │ │
│  │  - Botón "Regenerar sesión de aprendizaje"           │ │
│  │  - Lógica de habilitación/deshabilitación            │ │
│  └───────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────────┐
│ app/controllers/app/learning_sessions_controller.rb         │
│                                                             │
│  regenerate (nueva acción)                                 │
│  - Validar estado editable                                 │
│  - Transacción: resetear status y contenido               │
│  - Enqueue LearningSessionGenerationJob                   │
│  - Redirect con Turbo Stream                              │
└─────────────────────────────────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────────┐
│ app/jobs/learning_session_generation_job.rb                 │
│ (existente - sin cambios)                                   │
│                                                             │
│  - Genera todas las secciones                              │
│  - Actualiza status a completed/failed                     │
│  - Broadcast via Turbo Streams                             │
└─────────────────────────────────────────────────────────────┘
```

### Data Flow

```
1. Usuario hace clic en "Regenerar sesión de aprendizaje"
   ↓
2. Browser muestra confirmación (turbo_confirm)
   ↓
3. POST /app/courses/:course_id/weeks/:week_id/learning_session/regenerate
   ↓
4. Controller valida:
   - Learning session existe
   - Estado es editable (draft + curso activo)
   - No hay secciones regenerándose
   ↓
5. Transacción DB:
   - learning_session.status = :generating
   - learning_session.completed_at = nil
   - sections.update_all(status: :pending, content: nil, generated_at: nil, error_message: nil)
   ↓
6. Enqueue LearningSessionGenerationJob.perform_later(learning_session.id)
   ↓
7. Redirect a show page
   ↓
8. Job ejecuta en background:
   - Genera cada sección con IA
   - Actualiza status a completed/failed
   - Broadcast updates via Turbo Streams
   ↓
9. UI se actualiza en tiempo real mostrando progreso
```

## Components and Interfaces

### 1. View Partial: `app/views/app/learning_sessions/_header_actions.html.erb`

**Propósito**: Renderizar las acciones del header (botón de regenerar)

**Inputs**:
- `learning_session` (LearningSession): La sesión de aprendizaje actual
- `course` (TeachingAssignment): El curso actual
- `week` (SyllabusWeek): La semana actual

**Lógica**:
```ruby
# Verificar si alguna sección está regenerándose
section_regenerating = learning_session.learning_session_sections.exists?(status: :generating)

# Mostrar botón solo si:
# - Curso no está finished
# - Learning session está completed
# - Learning session está en draft
if !course.finished? && learning_session.completed? && learning_session.review_draft?
  # Renderizar botón con:
  # - button_classes(variant: :secondary, size: :sm)
  # - disabled si section_regenerating
  # - turbo_confirm con mensaje de confirmación
  # - POST a regenerate_app_course_week_learning_session_path
end
```

**Output**: HTML del botón de regenerar

### 2. Controller Action: `LearningSessionsController#regenerate`

**Ruta**: `POST /app/courses/:course_id/weeks/:week_id/learning_session/regenerate`

**Before Actions**:
- `set_course`: Carga el teaching assignment
- `set_week`: Carga la semana del sílabo
- `set_learning_session`: Carga la sesión de aprendizaje
- `ensure_editable`: Valida que sea editable

**Lógica**:
```ruby
def regenerate
  @learning_session.transaction do
    # Reset learning session status
    @learning_session.update!(status: :generating, completed_at: nil)

    # Reset all sections to pending
    @learning_session.learning_session_sections.update_all(
      status: :pending,
      content: nil,
      generated_at: nil,
      error_message: nil
    )
  end

  # Enqueue background job for regeneration
  LearningSessionGenerationJob.perform_later(@learning_session.id)

  redirect_to app_course_week_learning_session_path(@course, @week)
end
```

**Responses**:
- Success: Redirect a show page
- Error: Redirect con alert

### 3. Route Addition

**Archivo**: `config/routes.rb`

**Cambio**:
```ruby
namespace :app do
  resources :courses do
    resource :syllabus do
      resources :weeks, only: [] do
        resource :learning_session, only: [:show, :create] do
          post :regenerate  # NUEVA RUTA
          resources :sections, only: [], controller: 'learning_sessions' do
            member do
              post :regenerate, action: :regenerate_section
              patch :update, action: :update_section
            end
          end
        end
      end
    end
  end
end
```

**Helper generado**: `regenerate_app_course_week_learning_session_path(course, week)`

## Data Models

No se requieren cambios en los modelos. Se utilizan los campos existentes:

### LearningSession
- `status` (enum): pending → generating → completed/failed
- `completed_at` (datetime): Se resetea a nil durante regeneración
- `review_status` (enum): draft/finalized (solo draft permite regenerar)

### LearningSessionSection
- `status` (enum): pending → generating → completed/error
- `content` (text): Se limpia durante regeneración
- `generated_at` (datetime): Se resetea a nil
- `error_message` (text): Se limpia durante regeneración

## Error Handling

### Validaciones

1. **Learning session no existe**:
   - Handled by: `set_learning_session` before_action
   - Response: Redirect a syllabus con alert

2. **Learning session no es editable**:
   - Handled by: `ensure_editable` before_action
   - Response: Redirect con alert "La sesión no es editable"

3. **Curso está finished**:
   - Handled by: Lógica en vista (no mostrar botón)
   - Response: N/A (botón no visible)

4. **Sección regenerándose**:
   - Handled by: Lógica en vista (deshabilitar botón)
   - Response: Botón disabled, no confirmation dialog

### Errores de Transacción

```ruby
def regenerate
  @learning_session.transaction do
    # ... updates ...
  end
rescue ActiveRecord::RecordInvalid => e
  redirect_to app_course_week_learning_session_path(@course, @week),
              alert: "No se pudo regenerar: #{e.message}"
end
```

### Errores de Job

Manejados por `LearningSessionGenerationJob`:
- Actualiza status a `:failed`
- Broadcast error via Turbo Streams
- Log error en Rails.logger

## Testing Strategy

### Controller Tests

**Archivo**: `spec/requests/app/learning_sessions_spec.rb`

**Casos de prueba**:
1. POST regenerate con learning session editable → success
2. POST regenerate con learning session finalized → forbidden
3. POST regenerate con curso finished → forbidden
4. POST regenerate sin learning session → redirect con error
5. POST regenerate enqueue job correctamente
6. POST regenerate resetea status y contenido en transacción

### Integration Tests

**Archivo**: `spec/system/app/learning_sessions_spec.rb` (opcional)

**Casos de prueba**:
1. Botón visible cuando learning session es editable
2. Botón no visible cuando learning session es finalized
3. Botón disabled cuando sección está regenerándose
4. Confirmación aparece al hacer clic
5. Regeneración actualiza UI en tiempo real

## Dependencies

### Gems
- Ninguna nueva dependencia

### Existing Services
- `LearningSessionGenerationJob`: Reutilizado sin cambios
- `LearningSessionGeneratorService`: Reutilizado sin cambios
- `LearningSessionServices::Broadcaster`: Reutilizado sin cambios

### Existing Helpers
- `button_classes`: Para estilos consistentes
- `card_classes`: Para cards (ya usado en vista)

## Documentation Structure

### Archivos a modificar

1. **Vista principal**: `app/views/app/learning_sessions/show.html.erb`
   - Agregar render del partial `header_actions`

2. **Nuevo partial**: `app/views/app/learning_sessions/_header_actions.html.erb`
   - Implementar botón de regenerar

3. **Controller**: `app/controllers/app/learning_sessions_controller.rb`
   - Agregar acción `regenerate`
   - Agregar before_action para regenerate

4. **Routes**: `config/routes.rb`
   - Agregar ruta POST regenerate

5. **Locales**: `config/locales/es.yml`
   - Agregar traducciones para mensajes

### Archivos a crear

1. **Tests**: `spec/requests/app/learning_sessions_spec.rb` (si no existe)
   - Tests para acción regenerate

## Implementation Phases

### Phase 1: Backend (Controller + Routes)
1. Agregar ruta `post :regenerate` en routes.rb
2. Implementar acción `regenerate` en controller
3. Agregar before_action `ensure_editable` para regenerate

### Phase 2: Frontend (View)
1. Crear partial `_header_actions.html.erb`
2. Implementar lógica de botón (disabled, confirm, etc.) con texto directo en español
3. Integrar partial en `show.html.erb`

### Phase 3: Testing
1. Validar comportamiento end-to-end

## Rationale for Key Decisions

### 1. Reutilizar patrón de sílabo exactamente

**Decisión**: Copiar la estructura de `app/views/app/syllabus/_header_actions.html.erb`

**Razones**:
- Consistencia en UX: Usuario ya conoce el patrón
- Menos código nuevo: Reutilizar lógica probada
- Mantenibilidad: Cambios futuros se aplican a ambos
- Cumple requirement INT-023-2 (patrón visual consistente)

### 2. Usar transacción para resetear estado

**Decisión**: Envolver updates en `transaction do ... end`

**Razones**:
- Atomicidad: Todo o nada (requirement INT-023-7)
- Consistencia: Evitar estados intermedios inválidos
- Rollback automático: Si falla un update, se revierten todos
- Best practice de Rails para operaciones múltiples

### 3. No modificar LearningSessionGenerationJob

**Decisión**: Reutilizar job existente sin cambios

**Razones**:
- Job ya maneja generación completa correctamente
- Evitar duplicación de lógica
- Menor riesgo de bugs
- Cumple requirement INT-023-5 (background processing)

### 4. Deshabilitar botón durante regeneración de sección

**Decisión**: Verificar `section_regenerating` y deshabilitar botón

**Razones**:
- Evitar conflictos: No regenerar todo mientras una sección se regenera
- Consistencia con sílabo: Mismo comportamiento
- UX clara: Usuario ve que algo está en proceso
- Cumple requirement INT-023-6

### 5. Usar mismo helper button_classes

**Decisión**: `button_classes(variant: :secondary, size: :sm)`

**Razones**:
- Consistencia visual: Mismo estilo que sílabo
- Design system: Reutilizar componentes existentes
- Mantenibilidad: Cambios en design system se aplican automáticamente
- Cumple requirement INT-023-2

### 6. Confirmación con turbo_confirm

**Decisión**: Usar `data: { turbo_confirm: "mensaje" }`

**Razones**:
- Patrón Rails estándar: No requiere JavaScript custom
- Consistencia: Mismo patrón que sílabo
- Accesibilidad: Confirmación nativa del browser
- Cumple requirement INT-023-3

## Security Considerations

### Authorization

- `set_course` before_action valida ownership del teaching assignment
- `ensure_editable` valida que learning session sea editable
- Solo docentes con curso activo pueden regenerar

### Data Integrity

- Transacción garantiza atomicidad
- Validaciones de modelo previenen estados inválidos
- Job maneja errores y actualiza status a failed

### Input Validation

- No hay parámetros de usuario en regenerate (solo IDs de ruta)
- IDs validados por ActiveRecord (RecordNotFound si inválidos)
