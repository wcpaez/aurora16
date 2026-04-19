# Design Document

## Overview

Este documento describe el diseño para implementar la generación con IA de la sección "II. SECUENCIA DIDÁCTICA" en las sesiones de aprendizaje de Aurora16. La solución reutiliza completamente el patrón arquitectónico existente de generación de secciones de sílabo, extendiendo su funcionalidad para soportar un nuevo tipo de contenido generado con IA.

**Decisión clave de diseño**: No se creará un flujo paralelo o alternativo. Se reutilizará la infraestructura existente de:
- `SyllabusServices::SectionGenerator` para la lógica de generación
- `SyllabusServices::Prompts` para la construcción de prompts
- `SyllabusServices::Broadcaster` para las actualizaciones en tiempo real
- `SectionRegenerationJob` para el procesamiento asíncrono
- Turbo Streams para la actualización del UI

La secuencia didáctica se almacenará como una nueva sección en el modelo `SyllabusWeek`, similar a cómo se almacenan otras secciones generadas con IA. El contenido será una tabla HTML estructurada con tres momentos pedagógicos (INICIO, PROCESO, CIERRE) y cuatro columnas (MOMENTOS, ESTRATEGIAS DE ENSEÑANZA – APRENDIZAJE, RECURSOS / HERRAMIENTAS, TIEMPO).

## Architecture

### High-Level Flow

```
Usuario solicita generación
         ↓
Controller (LearningSessionsController)
         ↓
Job (LearningSessionSectionGenerationJob) ← Nuevo
         ↓
Service (SyllabusServices::SectionGenerator) ← Reutilizado
         ↓
Prompts (SyllabusServices::Prompts) ← Extendido
         ↓
LLM (Ruby LLM)
         ↓
Broadcaster (SyllabusServices::Broadcaster) ← Reutilizado
         ↓
Turbo Streams → UI actualizado
```

### Data Model Extension

No se requieren nuevas tablas. Se extenderá el modelo `SyllabusWeek` con un nuevo campo:

```ruby
# Migration
add_column :syllabus_weeks, :didactic_sequence, :text
add_column :syllabus_weeks, :didactic_sequence_status, :integer, default: 0
add_column :syllabus_weeks, :didactic_sequence_generated_at, :datetime
add_column :syllabus_weeks, :didactic_sequence_edited_at, :datetime
```

**Enum para status**:
```ruby
enum :didactic_sequence_status, {
  pending: 0,
  generating: 1,
  completed: 2,
  error: 3
}, prefix: :didactic_sequence
```

### Component Structure

```
app/
├── controllers/
│   └── app/
│       └── learning_sessions_controller.rb ← Nuevo controller
├── jobs/
│   └── learning_session_section_generation_job.rb ← Nuevo job
├── services/
│   └── syllabus_services/
│       ├── section_generator.rb ← Extendido (sin cambios)
│       ├── prompts.rb ← Extendido con nuevos métodos
│       └── broadcaster.rb ← Extendido con nuevos métodos
├── models/
│   └── syllabus_week.rb ← Extendido
└── views/
    └── app/
        └── learning_sessions/
            ├── show.html.erb ← Nueva vista
            └── _didactic_sequence_section.html.erb ← Nuevo partial
```

## Components and Interfaces

### 1. LearningSessionsController

**Responsabilidad**: Manejar las acciones de visualización y generación de la sesión de aprendizaje.

**Rutas**:
```ruby
namespace :app do
  resources :courses do
    resources :weeks, only: [] do
      resource :learning_session, only: [:show] do
        post :generate_didactic_sequence
        post :regenerate_didactic_sequence
      end
    end
  end
end
```

**Acciones principales**:

```ruby
class App::LearningSessionsController < App::BaseController
  before_action :set_course
  before_action :set_week
  before_action :ensure_syllabus_editable, only: [:generate_didactic_sequence, :regenerate_didactic_sequence]

  # GET /app/courses/:course_id/weeks/:week_id/learning_session
  def show
    @syllabus = @course.syllabus
    @week = @syllabus.syllabus_weeks.find(params[:week_id])
  end

  # POST /app/courses/:course_id/weeks/:week_id/learning_session/generate_didactic_sequence
  def generate_didactic_sequence
    @week.update!(didactic_sequence_status: :generating)
    LearningSessionSectionGenerationJob.perform_later(@week.id, :didactic_sequence)

    respond_to do |format|
      format.html { redirect_to app_course_week_learning_session_path(@course, @week) }
      format.turbo_stream
    end
  end

  # POST /app/courses/:course_id/weeks/:week_id/learning_session/regenerate_didactic_sequence
  def regenerate_didactic_sequence
    @week.update!(didactic_sequence_status: :generating)
    user_context = params[:user_context]
    LearningSessionSectionGenerationJob.perform_later(@week.id, :didactic_sequence, user_context)

    respond_to do |format|
      format.html { redirect_to app_course_week_learning_session_path(@course, @week) }
      format.turbo_stream
    end
  end

  private

  def set_course
    @course = current_user.teaching_assignments.find(params[:course_id])
  end

  def set_week
    @week = @course.syllabus.syllabus_weeks.find(params[:week_id])
  end

  def ensure_syllabus_editable
    return if @course.syllabus&.editable?
    redirect_to app_course_week_learning_session_path(@course, @week),
                alert: "El sílabo no es editable"
  end
end
```

### 2. LearningSessionSectionGenerationJob

**Responsabilidad**: Procesar la generación asíncrona de la sección de secuencia didáctica.

```ruby
class LearningSessionSectionGenerationJob < ApplicationJob
  queue_as :default

  def perform(week_id, section_type, user_context = nil)
    I18n.with_locale(:es) do
      week = SyllabusWeek.find(week_id)
      generator = LearningSessionServices::DidacticSequenceGenerator.new(
        week,
        user_context: user_context
      )
      generator.generate
    end
  rescue StandardError => e
    week = SyllabusWeek.find_by(id: week_id)
    if week
      week.update!(didactic_sequence_status: :error)
      LearningSessionServices::Broadcaster.new(week).didactic_sequence_error(e.message)
    end
    Sentry.capture_exception(e, extra: { week_id: week_id })
    raise
  end
end
```

### 3. LearningSessionServices::DidacticSequenceGenerator

**Responsabilidad**: Generar el contenido de la secuencia didáctica usando el LLM.

```ruby
module LearningSessionServices
  class DidacticSequenceGenerator
    attr_reader :week, :syllabus, :user_context, :previous_content

    def initialize(week, user_context: nil)
      @week = week
      @syllabus = week.syllabus
      @user_context = user_context.presence
      @previous_content = week.didactic_sequence
      @prompts = SyllabusServices::Prompts.new(@syllabus)
      @broadcaster = LearningSessionServices::Broadcaster.new(@week)
    end

    def generate
      @week.update!(didactic_sequence_status: :generating)
      @broadcaster.didactic_sequence_generating

      content = generate_content
      @week.update!(
        didactic_sequence: content,
        didactic_sequence_status: :completed,
        didactic_sequence_generated_at: Time.current,
        didactic_sequence_edited_at: nil
      )

      @broadcaster.didactic_sequence_completed
      { success: true }
    rescue StandardError => e
      @week.update!(didactic_sequence_status: :error)
      @broadcaster.didactic_sequence_error(e.message)
      { success: false, error: e.message }
    end

    private

    def generate_content
      base_prompt = @prompts.didactic_sequence(@week)
      prompt = @prompts.with_context(
        base_prompt,
        user_context: @user_context,
        previous_content: @previous_content
      )
      LlmClient.ask(prompt)
    end
  end
end
```

### 4. SyllabusServices::Prompts Extension

**Responsabilidad**: Construir los prompts para la generación de secuencia didáctica.

**Nuevos métodos**:

```ruby
# En app/services/syllabus_services/prompts.rb

def didactic_sequence(week)
  <<~PROMPT
    Genera únicamente la sección II. SECUENCIA DIDÁCTICA de una sesión de aprendizaje, usando principalmente la información del sílabo.

    CONTEXTO DEL SÍLABO:
    - Programa de estudios: #{@academic_program.name}
    - Módulo formativo: #{@modular_certification.name}
    - Unidad didáctica: #{@didactic_unit.name}
    - Capacidad: #{@didactic_unit.capacity_description}
    - Semana #{week.week_number}: #{week.learning_session}
    - Indicador de capacidad: #{week.capacity_indicator}
    - Indicadores de sesión: #{week.session_indicators}
    - Descripción de contenido: #{week.content_description}

    INDICADORES DE LOGRO DE LA UNIDAD:
    #{indicators_with_contents}

    INSTRUCCIONES:
    - Devuelve solo una tabla HTML simple.
    - La tabla debe tener estas columnas:
       1. MOMENTOS
       2. ESTRATEGIAS DE ENSEÑANZA – APRENDIZAJE
       3. RECURSOS / HERRAMIENTAS
       4. TIEMPO
    - Debe incluir siempre estos 3 momentos:
      - INICIO
      - PROCESO
      - CIERRE
    - En cada momento redacta actividades claras, concretas y coherentes con el sílabo.
    - En INICIO incluye motivación, recuperación de saberes previos y conflicto cognitivo.
    - En PROCESO incluye construcción del aprendizaje, desarrollo de actividades y acompañamiento docente.
    - En CIERRE incluye reflexión, metacognición y síntesis del aprendizaje.
    - Usa tono pedagógico, claro y operativo.
    - Basa la respuesta principalmente en el propósito de aprendizaje, competencias, capacidades, desempeños, evidencias, tema y recursos del sílabo.
    - No generes actividades de evaluación ni lista de cotejo.
    - No agregues texto fuera de la tabla.
    - Usa clases de Tailwind CSS para el estilo: border border-neutral-300, px-3 py-2, bg-neutral-100 para encabezados.

    FORMATO DE SALIDA (HTML):
    <table class="w-full border-collapse border border-neutral-300">
      <thead>
        <tr>
          <th class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold">MOMENTOS</th>
          <th class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold">ESTRATEGIAS DE ENSEÑANZA – APRENDIZAJE</th>
          <th class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold">RECURSOS / HERRAMIENTAS</th>
          <th class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold">TIEMPO</th>
        </tr>
      </thead>
      <tbody>
        <tr>
          <td class="border border-neutral-300 px-3 py-2 bg-neutral-50 font-semibold">INICIO</td>
          <td class="border border-neutral-300 px-3 py-2">...</td>
          <td class="border border-neutral-300 px-3 py-2">...</td>
          <td class="border border-neutral-300 px-3 py-2">...</td>
        </tr>
        <tr>
          <td class="border border-neutral-300 px-3 py-2 bg-neutral-50 font-semibold">PROCESO</td>
          <td class="border border-neutral-300 px-3 py-2">...</td>
          <td class="border border-neutral-300 px-3 py-2">...</td>
          <td class="border border-neutral-300 px-3 py-2">...</td>
        </tr>
        <tr>
          <td class="border border-neutral-300 px-3 py-2 bg-neutral-50 font-semibold">CIERRE</td>
          <td class="border border-neutral-300 px-3 py-2">...</td>
          <td class="border border-neutral-300 px-3 py-2">...</td>
          <td class="border border-neutral-300 px-3 py-2">...</td>
        </tr>
      </tbody>
    </table>

    Genera ÚNICAMENTE la tabla HTML, sin texto adicional.
  PROMPT
end
```

### 5. LearningSessionServices::Broadcaster

**Responsabilidad**: Enviar actualizaciones en tiempo real vía Turbo Streams.

```ruby
module LearningSessionServices
  class Broadcaster
    def initialize(week)
      @week = week
      @syllabus = week.syllabus
      @teaching_assignment = @syllabus.teaching_assignment
    end

    def didactic_sequence_generating
      broadcast_replace(
        "didactic_sequence_section",
        partial: "app/learning_sessions/didactic_sequence_generating"
      )
    end

    def didactic_sequence_completed
      broadcast_replace(
        "didactic_sequence_section",
        partial: "app/learning_sessions/didactic_sequence_section",
        locals: { week: @week }
      )
    end

    def didactic_sequence_error(error_message)
      broadcast_replace(
        "didactic_sequence_section",
        partial: "app/learning_sessions/didactic_sequence_error",
        locals: { error_message: error_message }
      )
    end

    private

    def broadcast_replace(target, partial:, locals: {})
      Turbo::StreamsChannel.broadcast_replace_to(
        "syllabus_#{@syllabus.id}",
        target: target,
        partial: partial,
        locals: locals
      )
    end
  end
end
```

### 6. View Components

**show.html.erb**:
```erb
<div class="space-y-6">
  <!-- I. INFORMACIÓN GENERAL -->
  <%= render "learning_session_general_info", week: @week %>

  <!-- II. SECUENCIA DIDÁCTICA -->
  <div id="didactic_sequence_section">
    <%= render "didactic_sequence_section", week: @week %>
  </div>

  <!-- Futuras secciones: III. ACTIVIDADES DE EVALUACIÓN, IV. LISTA DE COTEJO -->
</div>

<%= turbo_stream_from "syllabus_#{@syllabus.id}" %>
```

**_didactic_sequence_section.html.erb**:
```erb
<div class="<%= card_classes(padding: :md) %>">
  <div class="flex items-center justify-between mb-4">
    <h2 class="text-lg font-semibold text-neutral-900">
      II. SECUENCIA DIDÁCTICA
    </h2>

    <% if @week.syllabus.editable? %>
      <div class="flex gap-2">
        <% if @week.didactic_sequence_pending? || @week.didactic_sequence.blank? %>
          <%= button_to "Generar con IA",
                        generate_didactic_sequence_app_course_week_learning_session_path(@course, @week),
                        method: :post,
                        class: button_classes(variant: :ai, size: :sm) %>
        <% else %>
          <%= button_to "Regenerar",
                        regenerate_didactic_sequence_app_course_week_learning_session_path(@course, @week),
                        method: :post,
                        data: { turbo_frame: "regeneration_modal" },
                        class: button_classes(variant: :outline, size: :sm) %>
        <% end %>
      </div>
    <% end %>
  </div>

  <% if @week.didactic_sequence_generating? %>
    <%= render "didactic_sequence_generating" %>
  <% elsif @week.didactic_sequence_error? %>
    <%= render "didactic_sequence_error" %>
  <% elsif @week.didactic_sequence.present? %>
    <div class="overflow-x-auto">
      <%= @week.didactic_sequence.html_safe %>
    </div>
  <% else %>
    <p class="text-neutral-500 text-sm">
      Esta sección aún no ha sido generada. Haz clic en "Generar con IA" para crear la secuencia didáctica.
    </p>
  <% end %>
</div>
```

## Data Models

### SyllabusWeek Extension

```ruby
class SyllabusWeek < ApplicationRecord
  belongs_to :syllabus

  enum :didactic_sequence_status, {
    pending: 0,
    generating: 1,
    completed: 2,
    error: 3
  }, prefix: :didactic_sequence

  # Validations
  validates :week_number, presence: true,
            uniqueness: { scope: :syllabus_id },
            numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: 18 }

  # Scopes
  scope :with_didactic_sequence, -> { where.not(didactic_sequence: nil) }
  scope :didactic_sequence_completed, -> { where(didactic_sequence_status: :completed) }

  # Methods
  def didactic_sequence_editable?
    syllabus.editable? && !didactic_sequence_generating?
  end
end
```

## Error Handling

### Error Scenarios

1. **LLM API Failure**:
   - Capturar en `LearningSessionSectionGenerationJob`
   - Actualizar status a `:error`
   - Broadcast error message vía Turbo Streams
   - Log en Sentry

2. **Invalid Week**:
   - Validar en controller antes de enqueue job
   - Retornar 404 si week no existe
   - Retornar 403 si syllabus no es editable

3. **Timeout**:
   - Job retry con backoff exponencial (3 intentos)
   - Después de 3 intentos, marcar como error
   - Notificar al usuario vía Turbo Streams

### Error Messages

```ruby
# config/locales/es.yml
es:
  app:
    learning_sessions:
      didactic_sequence:
        generating: "Generando secuencia didáctica..."
        completed: "Secuencia didáctica generada exitosamente"
        error: "Error al generar la secuencia didáctica"
        not_editable: "El sílabo no es editable"
```

## Testing Strategy

### Unit Tests

1. **LearningSessionServices::DidacticSequenceGenerator**:
   - Test successful generation
   - Test error handling
   - Test prompt construction
   - Test status updates

2. **SyllabusServices::Prompts#didactic_sequence**:
   - Test prompt includes all required context
   - Test prompt format
   - Test with different week data

3. **SyllabusWeek Model**:
   - Test enum states
   - Test validations
   - Test scopes
   - Test editable? method

### Integration Tests

1. **LearningSessionsController**:
   - Test show action renders correctly
   - Test generate_didactic_sequence action
   - Test regenerate_didactic_sequence action
   - Test authorization (only owner can generate)
   - Test editable check

2. **LearningSessionSectionGenerationJob**:
   - Test job enqueues correctly
   - Test job processes successfully
   - Test job handles errors
   - Test retry logic

### Request Specs

```ruby
# spec/requests/app/learning_sessions_spec.rb
RSpec.describe "App::LearningSessionsController", type: :request do
  let(:user) { create(:user) }
  let(:teaching_assignment) { create(:teaching_assignment, user: user) }
  let(:syllabus) { create(:syllabus, teaching_assignment: teaching_assignment, review_status: :draft) }
  let(:week) { create(:syllabus_week, syllabus: syllabus) }

  before { sign_in user }

  describe "GET /app/courses/:course_id/weeks/:week_id/learning_session" do
    it "renders the learning session page" do
      get app_course_week_learning_session_path(teaching_assignment, week)
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /app/courses/:course_id/weeks/:week_id/learning_session/generate_didactic_sequence" do
    it "enqueues the generation job" do
      expect {
        post generate_didactic_sequence_app_course_week_learning_session_path(teaching_assignment, week)
      }.to have_enqueued_job(LearningSessionSectionGenerationJob)
    end

    it "updates the status to generating" do
      post generate_didactic_sequence_app_course_week_learning_session_path(teaching_assignment, week)
      expect(week.reload.didactic_sequence_status).to eq("generating")
    end
  end
end
```

## Dependencies

### Existing Dependencies (Reused)

- **Ruby LLM**: Para integración con modelos de lenguaje
- **Turbo Rails**: Para actualizaciones en tiempo real
- **Solid Queue**: Para procesamiento asíncrono
- **Sentry**: Para tracking de errores

### No New Dependencies Required

La implementación reutiliza completamente la infraestructura existente. No se requieren nuevas gems ni servicios externos.

## Implementation Phases

### Phase 1: Data Model Extension
- Migración para agregar campos a `SyllabusWeek`
- Actualizar modelo con enum y validaciones
- Tests unitarios del modelo

### Phase 2: Service Layer
- Crear `LearningSessionServices::DidacticSequenceGenerator`
- Extender `SyllabusServices::Prompts` con método `didactic_sequence`
- Crear `LearningSessionServices::Broadcaster`
- Tests unitarios de servicios

### Phase 3: Job Layer
- Crear `LearningSessionSectionGenerationJob`
- Tests de integración del job

### Phase 4: Controller Layer
- Crear `App::LearningSessionsController`
- Agregar rutas
- Tests de request

### Phase 5: View Layer
- Crear vistas y partials
- Implementar Turbo Streams
- Styling con Design System

### Phase 6: Integration Testing
- Tests end-to-end
- Validación de regeneración con comentarios
- Validación de Turbo Streams

## Rationale for Key Decisions

### 1. Reutilizar Patrón de Sílabo

**Decisión**: Usar exactamente el mismo patrón arquitectónico que las secciones de sílabo.

**Rationale**:
- Consistencia en la experiencia del usuario
- Reutilización de código probado y estable
- Menor complejidad de mantenimiento
- Facilita futuras extensiones (secciones III y IV)
- Evita duplicación de lógica de generación con IA

### 2. Almacenar en SyllabusWeek

**Decisión**: Agregar campos a `SyllabusWeek` en lugar de crear una nueva tabla.

**Rationale**:
- La secuencia didáctica es específica de cada semana
- Relación 1:1 entre semana y secuencia didáctica
- Simplifica queries y relaciones
- Mantiene cohesión de datos relacionados
- Facilita la navegación y acceso a datos

### 3. Tabla HTML como Output

**Decisión**: Generar tabla HTML directamente desde el LLM.

**Rationale**:
- Formato visual claro y estructurado
- Fácil de renderizar en la vista
- Permite styling con Tailwind CSS
- Consistente con otras tablas del sistema
- Editable como HTML si el usuario lo requiere

### 4. Turbo Streams para Updates

**Decisión**: Usar Turbo Streams para actualizaciones en tiempo real.

**Rationale**:
- Experiencia de usuario fluida sin recargas
- Consistente con el patrón de sílabo
- Feedback inmediato del estado de generación
- Infraestructura ya existente y probada

### 5. Regeneración con Comentarios

**Decisión**: Soportar regeneración con contexto del usuario.

**Rationale**:
- Permite ajustes iterativos del contenido
- Empodera al docente para personalizar
- Consistente con el patrón de sílabo
- Mejora la calidad del contenido generado

### 6. Namespace LearningSessionServices

**Decisión**: Crear un nuevo namespace para servicios de sesión de aprendizaje.

**Rationale**:
- Separación de responsabilidades
- Facilita futuras extensiones (secciones III y IV)
- Mantiene organización del código
- Permite reutilizar servicios de sílabo sin acoplamiento

### 7. No Crear Modelo Separado

**Decisión**: No crear un modelo `LearningSession` separado.

**Rationale**:
- `SyllabusWeek` ya representa la sesión de aprendizaje
- Evita duplicación de datos
- Simplifica relaciones
- Mantiene consistencia con el modelo actual
- Reduce complejidad de migraciones

## Security Considerations

1. **Authorization**: Solo el docente propietario del curso puede generar/regenerar
2. **Editable Check**: Solo sílabos en estado `draft` permiten generación
3. **Input Sanitization**: Sanitizar `user_context` antes de enviar al LLM
4. **HTML Safety**: Usar `html_safe` solo después de validar el HTML generado
5. **Rate Limiting**: Considerar rate limiting para evitar abuso de generación con IA

## Performance Considerations

1. **Async Processing**: Generación en background para no bloquear UI
2. **Turbo Streams**: Updates eficientes sin recargar página completa
3. **Caching**: Considerar cachear prompts base si son costosos de construir
4. **Database Indexes**: Agregar índice en `didactic_sequence_status` si se hacen queries frecuentes
5. **LLM Timeout**: Configurar timeout apropiado para llamadas al LLM (30-60 segundos)

## Future Extensions

Esta implementación deja el camino preparado para:

1. **Sección III. ACTIVIDADES DE EVALUACIÓN**: Seguir el mismo patrón
2. **Sección IV. LISTA DE COTEJO / EVALUACIÓN**: Seguir el mismo patrón
3. **Edición Manual**: Permitir edición del HTML generado
4. **Versionado**: Guardar historial de regeneraciones
5. **Templates**: Permitir templates personalizados por organización
6. **Export**: Exportar sesión de aprendizaje a Word/PDF
