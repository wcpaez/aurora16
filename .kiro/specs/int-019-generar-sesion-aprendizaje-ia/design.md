# Design Document

## Overview

Esta funcionalidad implementa la generación automática de sesiones de aprendizaje con IA para Aurora16, siguiendo el mismo patrón arquitectónico y de interacción que el flujo actual de generación de syllabus. La solución reutiliza componentes, servicios y patrones existentes para mantener consistencia en la experiencia de usuario y facilitar el mantenimiento.

### Key Design Decisions

1. **Reutilización del patrón Syllabus**: Seguir exactamente el mismo flujo de generación, visualización y regeneración que syllabus para mantener consistencia y reducir complejidad.

2. **Modelo de datos similar**: Crear `LearningSession` y `LearningSessionSection` con estructura análoga a `Syllabus` y `SyllabusSection`.

3. **Relación 1:1 con SyllabusWeek**: Cada semana puede tener una sesión de aprendizaje asociada.

4. **Generación contextual**: Obtener automáticamente el contexto desde `TeachingAssignment`, `Syllabus`, `Organization` y `SyllabusWeek`.

5. **Sin edición libre**: Solo permitir modificaciones mediante regeneración de secciones con instrucciones textuales.

6. **Turbo Streams para tiempo real**: Usar el mismo patrón de Action Cable que syllabus para actualizaciones en tiempo real.

## Architecture

### Component Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                      Week Card (View)                        │
│  - Botón "Generar Sesión de Aprendizaje" (AI style)        │
│  - Navega a /weeks/:weekId/learning_session                 │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│            LearningSessionsController                        │
│  - show: Muestra sesión existente o crea nueva              │
│  - regenerate: Regenera toda la sesión                      │
│  - regenerate_section: Regenera una sección específica      │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│          LearningSessionGenerationJob                        │
│  - Genera todas las secciones de la sesión                  │
│  - Usa LearningSessionGeneratorService                      │
│  - Broadcast updates via Turbo Streams                      │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│       LearningSessionGeneratorService                        │
│  - Construye contexto desde SyllabusWeek                    │
│  - Genera prompt genérico con datos dinámicos               │
│  - Parsea respuesta LLM en secciones estructuradas          │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                    LLM Service                               │
│  - Envía prompt al modelo de lenguaje                       │
│  - Retorna contenido estructurado                           │
└─────────────────────────────────────────────────────────────┘
```

### Data Flow

1. **Generación inicial**:
   - Usuario hace clic en "Generar Sesión de Aprendizaje" en week card
   - Navega a `/weeks/:weekId/learning_session`
   - Controller crea `LearningSession` con status `generating`
   - Crea placeholders de `LearningSessionSection` con status `pending`
   - Enqueue `LearningSessionGenerationJob`
   - Job genera cada sección secuencialmente
   - Broadcast updates via Turbo Streams
   - UI se actualiza en tiempo real

2. **Regeneración de sección**:
   - Usuario hace clic en "Regenerar" en una sección
   - Modal solicita instrucciones textuales
   - Controller actualiza section status a `generating`
   - Enqueue `LearningSessionSectionRegenerationJob`
   - Job regenera solo esa sección con instrucciones
   - Broadcast update via Turbo Streams
   - UI se actualiza en tiempo real

3. **Obtención de contexto**:
   ```
   SyllabusWeek → Syllabus → TeachingAssignment → CourseOffering → Organization
                                                 ↓
                                           DidacticUnit
   ```

## Components and Interfaces

### Models

#### LearningSession

```ruby
class LearningSession < ApplicationRecord
  # Associations
  belongs_to :syllabus_week
  has_many :learning_session_sections, dependent: :destroy

  # Delegations
  delegate :syllabus, to: :syllabus_week
  delegate :teaching_assignment, to: :syllabus
  delegate :organization, :didactic_unit, :course_offering, to: :teaching_assignment

  # Enums
  enum :status, { pending: 0, generating: 1, completed: 2, failed: 3 }

  # Validations
  validates :syllabus_week_id, uniqueness: true

  # Methods
  def to_context_data
    # Serializa datos para el prompt del LLM
  end

  def editable?
    # Solo editable si syllabus está en draft y curso activo
    syllabus.editable?
  end
end
```

#### LearningSessionSection

```ruby
class LearningSessionSection < ApplicationRecord
  # Associations
  belongs_to :learning_session

  # Enums
  enum :section_type, {
    general_info: 0,                    # I. Información General
    didactic_sequence_inicio: 1,        # II. Secuencia Didáctica - Inicio
    didactic_sequence_proceso: 2,       # II. Secuencia Didáctica - Proceso
    didactic_sequence_cierre: 3,        # II. Secuencia Didáctica - Cierre
    evaluation_activity: 4,             # III. Actividad de Evaluación
    evaluation_instrument: 5            # III. Instrumento de Evaluación
  }

  enum :status, { pending: 0, generating: 1, completed: 2, error: 3 }

  # Validations
  validates :section_type, presence: true, uniqueness: { scope: :learning_session_id }
  validates :position, presence: true

  # Scopes
  scope :ordered, -> { order(:position) }
end
```

### Controllers

#### App::LearningSessionsController

```ruby
module App
  class LearningSessionsController < BaseController
    before_action :set_week
    before_action :set_course
    before_action :load_active_courses
    before_action :set_learning_session, only: [:show, :regenerate, :regenerate_section]
    before_action :ensure_learning_session_editable, only: [:regenerate, :regenerate_section]

    # GET /weeks/:week_id/learning_session
    def show
      # Si no existe, crear y generar
      unless @learning_session
        @learning_session = @week.create_learning_session!(status: :generating)
        create_section_placeholders(@learning_session)
        LearningSessionGenerationJob.perform_later(@learning_session.id)
      end

      @sections = @learning_session.learning_session_sections.ordered
    end

    # POST /weeks/:week_id/learning_session/regenerate
    def regenerate
      # Similar a syllabus regenerate
    end

    # POST /weeks/:week_id/learning_session/sections/:id/regenerate
    def regenerate_section
      # Similar a syllabus regenerate_section
    end

    private

    def create_section_placeholders(learning_session)
      LearningSessionGeneratorService::SECTIONS.each do |config|
        learning_session.learning_session_sections.find_or_create_by!(
          section_type: config[:type]
        ) do |section|
          section.position = config[:position]
          section.status = :pending
        end
      end
    end
  end
end
```

### Services

#### LearningSessionGeneratorService

```ruby
class LearningSessionGeneratorService
  SECTIONS = [
    { type: :general_info, position: 1 },
    { type: :didactic_sequence_inicio, position: 2 },
    { type: :didactic_sequence_proceso, position: 3 },
    { type: :didactic_sequence_cierre, position: 4 },
    { type: :evaluation_activity, position: 5 },
    { type: :evaluation_instrument, position: 6 }
  ].freeze

  def initialize(learning_session)
    @learning_session = learning_session
    @week = learning_session.syllabus_week
    @syllabus = @week.syllabus
    @teaching_assignment = @syllabus.teaching_assignment
  end

  def generate_all_sections
    # Genera todas las secciones secuencialmente
    SECTIONS.each do |config|
      section = @learning_session.learning_session_sections.find_by(section_type: config[:type])
      generate_section(section)
    end

    @learning_session.update!(status: :completed, completed_at: Time.current)
  end

  def generate_section(section, user_context: nil)
    section.update!(status: :generating)

    prompt = build_prompt(section.section_type, user_context)
    response = call_llm(prompt)
    content = parse_response(response, section.section_type)

    section.update!(
      content: content,
      status: :completed,
      generated_at: Time.current
    )

    broadcast_section_update(section)
  rescue => e
    section.update!(
      status: :error,
      error_message: e.message
    )
    broadcast_section_update(section)
  end

  private

  def build_context_data
    {
      organization_name: @teaching_assignment.organization.name,
      didactic_unit_name: @teaching_assignment.didactic_unit.name,
      session_name: @week.learning_session,
      achievement_indicator: @week.capacity_indicator,
      session_indicators: @week.session_indicators,
      evaluation_instrument: @week.evaluation_instrument,
      theoretical_hours: @teaching_assignment.didactic_unit.theoretical_hours,
      practical_hours: @teaching_assignment.didactic_unit.practical_hours,
      syllabus_summary: @syllabus.syllabus_sections.find_by(section_type: :summary)&.content,
      syllabus_competency: @syllabus.syllabus_sections.find_by(section_type: :competency_unit)&.content,
      syllabus_methodology: @syllabus.syllabus_sections.find_by(section_type: :methodology)&.content
    }
  end

  def build_prompt(section_type, user_context = nil)
    context = build_context_data

    base_prompt = <<~PROMPT
      Genera una sesión de aprendizaje siguiendo exactamente la estructura institucional definida.

      Contexto:
      - Organización: #{context[:organization_name]}
      - Unidad Didáctica: #{context[:didactic_unit_name]}
      - Sesión: #{context[:session_name]}
      - Indicador de logro: #{context[:achievement_indicator]}
      - Horas teóricas: #{context[:theoretical_hours]}
      - Horas prácticas: #{context[:practical_hours]}
      - Instrumento de evaluación: #{context[:evaluation_instrument]}

      Sumilla del sílabo:
      #{context[:syllabus_summary]}

      Competencia del módulo:
      #{context[:syllabus_competency]}
    PROMPT

    section_prompt = section_specific_prompt(section_type, context)

    if user_context.present?
      base_prompt += "\n\nInstrucciones adicionales del usuario:\n#{user_context}"
    end

    base_prompt + "\n\n" + section_prompt
  end

  def section_specific_prompt(section_type, context)
    case section_type
    when :general_info
      <<~PROMPT
        Genera la sección I. Información General con:
        - Sesión de Aprendizaje: #{context[:session_name]}
        - Indicador de logro: #{context[:achievement_indicator]}
      PROMPT
    when :didactic_sequence_inicio
      <<~PROMPT
        Genera el momento INICIO de la secuencia didáctica con:
        - Estrategia pedagógica
        - Actividades enumeradas (3-5 actividades)
        - Recursos necesarios
        - Tiempo en minutos (aproximadamente 20% del tiempo total)
      PROMPT
    when :didactic_sequence_proceso
      <<~PROMPT
        Genera el momento PROCESO de la secuencia didáctica con:
        - Estrategia pedagógica
        - Actividades enumeradas (5-8 actividades)
        - Recursos necesarios
        - Tiempo en minutos (aproximadamente 60% del tiempo total)
      PROMPT
    when :didactic_sequence_cierre
      <<~PROMPT
        Genera el momento CIERRE de la secuencia didáctica con:
        - Estrategia pedagógica
        - Actividades enumeradas (2-4 actividades)
        - Recursos necesarios
        - Tiempo en minutos (aproximadamente 20% del tiempo total)
      PROMPT
    when :evaluation_activity
      <<~PROMPT
        Genera la tabla de actividad de evaluación con:
        - Indicador de logro: #{context[:achievement_indicator]}
        - Técnica de evaluación
        - Instrumento: #{context[:evaluation_instrument]}
        - Peso (porcentaje)
        - Momento (durante la sesión o al final)
      PROMPT
    when :evaluation_instrument
      <<~PROMPT
        Genera el instrumento de evaluación completo:
        #{context[:evaluation_instrument] == 'Rúbrica' ? 'Rúbrica con criterios, niveles de desempeño y puntajes' : 'Lista de cotejo con criterios e indicadores'}
      PROMPT
    end
  end

  def call_llm(prompt)
    # Usar el mismo servicio LLM que syllabus
    LlmService.generate(prompt)
  end

  def parse_response(response, section_type)
    # Parsear respuesta del LLM según el tipo de sección
    # Retornar contenido estructurado
    response
  end

  def broadcast_section_update(section)
    Turbo::StreamsChannel.broadcast_replace_to(
      "learning_session_#{@learning_session.id}",
      target: "learning_session_section_#{section.id}",
      partial: "app/learning_sessions/section",
      locals: { section: section }
    )
  end
end
```

### Jobs

#### LearningSessionGenerationJob

```ruby
class LearningSessionGenerationJob < ApplicationJob
  queue_as :default

  def perform(learning_session_id)
    learning_session = LearningSession.find(learning_session_id)

    start_time = Time.current

    service = LearningSessionGeneratorService.new(learning_session)
    service.generate_all_sections

    duration = Time.current - start_time
    learning_session.update!(
      generation_duration_seconds: duration.to_i,
      llm_model: LlmService.model_name
    )

  rescue => e
    learning_session.update!(status: :failed)
    Rails.logger.error("LearningSession generation failed: #{e.message}")
    raise
  end
end
```

#### LearningSessionSectionRegenerationJob

```ruby
class LearningSessionSectionRegenerationJob < ApplicationJob
  queue_as :default

  def perform(section_id, user_context = nil)
    section = LearningSessionSection.find(section_id)
    learning_session = section.learning_session

    service = LearningSessionGeneratorService.new(learning_session)
    service.generate_section(section, user_context: user_context)

  rescue => e
    section.update!(status: :error, error_message: e.message)
    Rails.logger.error("LearningSessionSection regeneration failed: #{e.message}")
    raise
  end
end
```

## Data Models

### Database Schema

```ruby
# Migration: create_learning_sessions
create_table :learning_sessions do |t|
  t.references :syllabus_week, null: false, foreign_key: true, index: { unique: true }
  t.integer :status, default: 0, null: false
  t.string :llm_model
  t.integer :generation_duration_seconds
  t.datetime :completed_at

  t.timestamps
end

# Migration: create_learning_session_sections
create_table :learning_session_sections do |t|
  t.references :learning_session, null: false, foreign_key: true
  t.integer :section_type, null: false
  t.integer :position, null: false
  t.integer :status, default: 0, null: false
  t.text :content
  t.text :error_message
  t.datetime :generated_at
  t.datetime :edited_at

  t.timestamps
end

add_index :learning_session_sections, [:learning_session_id, :section_type], unique: true, name: 'index_ls_sections_on_session_and_type'
```

### Relationships

```
SyllabusWeek (1) ──── (1) LearningSession
                            │
                            │ (1)
                            │
                            ▼ (N)
                    LearningSessionSection
```

## Error Handling

### Generation Errors

1. **LLM API failure**: Marcar sección como `error`, guardar mensaje, permitir retry
2. **Parsing errors**: Guardar respuesta raw, marcar como `error`, notificar
3. **Timeout**: Configurar timeout razonable (60s), marcar como `error` si excede
4. **Invalid context**: Validar que existan datos necesarios antes de generar

### User Feedback

- Mostrar spinner durante generación
- Mostrar mensaje de error si falla
- Permitir regenerar sección fallida
- Broadcast updates en tiempo real

## Testing Strategy

### Unit Tests

- `LearningSession` model validations y métodos
- `LearningSessionSection` model validations y scopes
- `LearningSessionGeneratorService` context building y prompt generation
- Parsing de respuestas LLM

### Integration Tests

- Flujo completo de generación desde week card
- Regeneración de sección con instrucciones
- Broadcast de updates via Turbo Streams
- Manejo de errores en generación

### System Tests

- Usuario hace clic en "Generar Sesión de Aprendizaje"
- Usuario ve secciones generándose en tiempo real
- Usuario regenera una sección específica
- Usuario ve contenido actualizado sin reload

## Dependencies

### Existing Dependencies (Reused)

- `ruby-llm` gem para integración con LLM
- Turbo Rails para Turbo Streams
- Action Cable para WebSockets
- Solid Queue para background jobs

### New Dependencies

Ninguna. Reutilizamos todas las dependencias existentes.

## Routes

```ruby
# config/routes.rb
namespace :app do
  resources :courses do
    resource :syllabus do
      # ... existing syllabus routes
    end
  end
end

# New routes
resources :weeks, only: [] do
  resource :learning_session, only: [:show], controller: 'app/learning_sessions' do
    post :regenerate
    post 'sections/:id/regenerate', to: 'app/learning_sessions#regenerate_section', as: :regenerate_section
  end
end
```

## Views Structure

```
app/views/app/learning_sessions/
├── show.html.erb                 # Vista principal
├── _section.html.erb             # Partial para cada sección
├── _regenerate_modal.html.erb    # Modal para regenerar sección
└── _loading_state.html.erb       # Estado de carga
```

## UI/UX Patterns

### Week Card Button

```erb
<% if week.learning_session.nil? %>
  <%= link_to week_learning_session_path(week),
      class: button_classes(variant: :ai, size: :sm) do %>
    <span class="flex items-center gap-2">
      <%= inline_svg_tag "icons/sparkles.svg", class: "w-4 h-4" %>
      Generar Sesión de Aprendizaje
    </span>
  <% end %>
<% else %>
  <%= link_to week_learning_session_path(week),
      class: button_classes(variant: :outline, size: :sm) do %>
    Ver Sesión de Aprendizaje
  <% end %>
<% end %>
```

### Section Card (Reuse Syllabus Pattern)

```erb
<div id="learning_session_section_<%= section.id %>"
     class="<%= card_classes(padding: :md) %>">
  <div class="flex items-center justify-between mb-4">
    <h3 class="text-lg font-semibold">
      <%= t("activerecord.attributes.learning_session_section.section_types.#{section.section_type}") %>
    </h3>

    <% if section.completed? && @learning_session.editable? %>
      <%= button_to regenerate_section_week_learning_session_path(@week, section),
          method: :post,
          class: button_classes(variant: :ghost, size: :sm),
          data: { turbo_frame: "regenerate_modal" } do %>
        Regenerar
      <% end %>
    <% end %>
  </div>

  <% if section.generating? %>
    <%= render "loading_state" %>
  <% elsif section.error? %>
    <div class="text-error-600">
      Error: <%= section.error_message %>
    </div>
  <% elsif section.completed? %>
    <div class="prose max-w-none">
      <%= simple_format(section.content) %>
    </div>
  <% end %>
</div>
```

## Implementation Phases

### Phase 1: Data Models & Migrations
- Crear modelos `LearningSession` y `LearningSessionSection`
- Crear migraciones
- Definir relaciones y validaciones
- Agregar i18n translations

### Phase 2: Service Layer
- Implementar `LearningSessionGeneratorService`
- Implementar construcción de contexto
- Implementar generación de prompts
- Implementar parsing de respuestas

### Phase 3: Background Jobs
- Implementar `LearningSessionGenerationJob`
- Implementar `LearningSessionSectionRegenerationJob`
- Configurar Turbo Streams broadcasts

### Phase 4: Controller & Routes
- Implementar `App::LearningSessionsController`
- Agregar rutas
- Implementar acciones (show, regenerate, regenerate_section)

### Phase 5: Views & UI
- Crear vistas de learning session
- Actualizar week card con botón
- Implementar modales de regeneración
- Agregar estados de carga

### Phase 6: Real-time Updates
- Configurar Action Cable subscriptions
- Implementar Turbo Streams updates
- Probar actualizaciones en tiempo real

### Phase 7: Testing & Polish
- Escribir tests unitarios
- Escribir tests de integración
- Escribir tests de sistema
- Refinar UI/UX

## Rationale for Key Decisions

### ¿Por qué reutilizar el patrón de Syllabus?

1. **Consistencia**: Los usuarios ya conocen el flujo de syllabus
2. **Mantenibilidad**: Menos código duplicado, más fácil de mantener
3. **Velocidad**: Reutilizar componentes acelera el desarrollo
4. **Calidad**: Patrón ya probado y validado

### ¿Por qué 6 secciones en lugar de 3?

La secuencia didáctica tiene 3 momentos (inicio, proceso, cierre), pero cada uno necesita su propia sección para:
- Permitir regeneración independiente de cada momento
- Facilitar el parsing de respuestas LLM
- Mejorar la granularidad de control para el usuario

### ¿Por qué relación 1:1 con SyllabusWeek?

- Cada semana tiene una única sesión de aprendizaje
- Simplifica la lógica de negocio
- Facilita la navegación desde week card

### ¿Por qué no permitir edición libre?

- Mantener consistencia con syllabus
- Evitar romper la estructura institucional
- Forzar uso de IA para mantener calidad
- Simplificar la implementación

### ¿Por qué obtener contexto automáticamente?

- Evitar hardcodear datos institucionales
- Hacer el sistema más flexible y reutilizable
- Reducir errores de configuración
- Facilitar el mantenimiento

## Security Considerations

1. **Authorization**: Verificar que el usuario sea dueño del teaching assignment
2. **Validation**: Validar que el syllabus esté en draft antes de permitir edición
3. **Rate limiting**: Limitar regeneraciones para evitar abuso de API LLM
4. **Input sanitization**: Sanitizar instrucciones de usuario antes de enviar al LLM

## Performance Considerations

1. **Background jobs**: Generación asíncrona para no bloquear UI
2. **Turbo Streams**: Updates parciales en lugar de full page reload
3. **Eager loading**: Cargar relaciones necesarias para evitar N+1
4. **Caching**: Considerar cachear contexto si es costoso de construir

## Monitoring & Observability

1. **Job monitoring**: Usar Mission Control Jobs para monitorear generaciones
2. **Error tracking**: Sentry captura errores de generación
3. **Metrics**: Trackear duración de generación, tasa de éxito/fallo
4. **Logs**: Loggear prompts y respuestas para debugging (con cuidado de PII)
