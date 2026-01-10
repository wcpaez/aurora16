# Design Document: Syllabus Generation with AI

## Overview

Este documento describe el diseño técnico para la funcionalidad de generación de sílabos con IA en Aurora16. El sistema permite a los docentes generar sílabos completos para sus cursos asignados, combinando datos existentes del sistema con contenido generado por LLM mediante streaming en tiempo real.

La arquitectura se basa en:
- **RubyLLM** para integración con modelos de lenguaje
- **ActionCable** para streaming de actualizaciones en tiempo real
- **Turbo Streams** para actualización dinámica de la UI
- **Background Jobs** para procesamiento asíncrono de generación

## Architecture

```mermaid
flowchart TB
    subgraph Browser
        UI[Syllabus UI]
        WS[WebSocket Client]
    end

    subgraph Rails
        Controller[SyllabusController]
        Channel[SyllabusChannel]
        Job[SyllabusGenerationJob]
        Service[SyllabusGeneratorService]
    end

    subgraph External
        LLM[LLM API via RubyLLM]
    end

    subgraph Database
        Syllabus[(Syllabus)]
        Sections[(SyllabusSections)]
        Weeks[(SyllabusWeeks)]
    end

    UI -->|1. Start Generation| Controller
    Controller -->|2. Create Syllabus| Syllabus
    Controller -->|3. Enqueue| Job
    Job -->|4. Generate| Service
    Service -->|5. Stream| LLM
    Service -->|6. Save Section| Sections
    Service -->|7. Save Week| Weeks
    Service -->|8. Broadcast| Channel
    Channel -->|9. Push Update| WS
    WS -->|10. Update DOM| UI
```

## Components and Interfaces

### 1. Models

#### Syllabus
```ruby
# app/models/syllabus.rb
class Syllabus < ApplicationRecord
  belongs_to :teaching_assignment
  has_many :syllabus_sections, dependent: :destroy
  has_many :syllabus_weeks, dependent: :destroy

  enum :status, { pending: 0, generating: 1, completed: 2, failed: 3 }

  validates :teaching_assignment_id, uniqueness: true
  validates :start_date, presence: true
  validates :academic_approach, length: { maximum: 2000 }, allow_blank: true
end
```

#### SyllabusSection
```ruby
# app/models/syllabus_section.rb
class SyllabusSection < ApplicationRecord
  belongs_to :syllabus

  enum :section_type, {
    general_info: 0,      # I. Información General
    summary: 1,           # II. Sumilla
    competency_unit: 2,   # III. Unidad de Competencia
    capabilities: 3,      # IV. Capacidades e Indicadores
    weekly_schedule: 4,   # V. Programación Semanal (metadata)
    methodology: 5,       # VI. Metodología
    resources: 6,         # VII. Ambientes y Recursos
    evaluation: 7         # VIII. Evaluación
  }

  enum :status, { pending: 0, generating: 1, completed: 2, error: 3 }

  validates :section_type, presence: true
  validates :position, presence: true
end
```

#### SyllabusWeek
```ruby
# app/models/syllabus_week.rb
class SyllabusWeek < ApplicationRecord
  belongs_to :syllabus

  enum :week_type, { regular: 0, recovery_process: 1, recovery_evaluation: 2 }

  validates :week_number, presence: true,
            numericality: { greater_than: 0, less_than_or_equal_to: 18 }
  validates :week_number, uniqueness: { scope: :syllabus_id }
  validates :start_date, :end_date, presence: true
end
```

### 2. Controllers

#### App::SyllabusController
```ruby
# app/controllers/app/syllabus_controller.rb
module App
  class SyllabusController < BaseController
    before_action :set_course
    before_action :set_syllabus, only: [:show, :regenerate]

    # GET /app/courses/:course_id/syllabus
    def show
      # Renders syllabus view with all sections
    end

    # GET /app/courses/:course_id/syllabus/new
    def new
      # Renders modal form for start_date and academic_approach
    end

    # POST /app/courses/:course_id/syllabus
    def create
      @syllabus = @course.build_syllabus(syllabus_params)
      if @syllabus.save
        SyllabusGenerationJob.perform_later(@syllabus.id)
        redirect_to app_course_syllabus_path(@course)
      else
        render :new, status: :unprocessable_entity
      end
    end

    # POST /app/courses/:course_id/syllabus/regenerate
    def regenerate
      @syllabus.update!(status: :generating)
      @syllabus.syllabus_sections.update_all(status: :pending)
      @syllabus.syllabus_weeks.destroy_all
      SyllabusGenerationJob.perform_later(@syllabus.id)
      redirect_to app_course_syllabus_path(@course)
    end

    # PATCH /app/courses/:course_id/syllabus/sections/:id
    def update_section
      @section = @syllabus.syllabus_sections.find(params[:id])
      @section.update!(content: params[:content], edited_at: Time.current)
      head :ok
    end

    private

    def set_course
      @course = current_user_courses.find(params[:course_id])
    end

    def set_syllabus
      @syllabus = @course.syllabus || redirect_to(new_app_course_syllabus_path(@course))
    end

    def syllabus_params
      params.require(:syllabus).permit(:start_date, :academic_approach)
    end
  end
end
```

### 3. ActionCable Channel

```ruby
# app/channels/syllabus_channel.rb
class SyllabusChannel < ApplicationCable::Channel
  def subscribed
    syllabus = Syllabus.find(params[:syllabus_id])
    # Verify user owns this syllabus
    if syllabus.teaching_assignment.user_id == current_user.id
      stream_for syllabus
    else
      reject
    end
  end
end
```

### 4. Background Job

```ruby
# app/jobs/syllabus_generation_job.rb
class SyllabusGenerationJob < ApplicationJob
  queue_as :default

  def perform(syllabus_id)
    syllabus = Syllabus.find(syllabus_id)
    SyllabusGeneratorService.new(syllabus).generate
  rescue => e
    syllabus.update!(status: :failed)
    Sentry.capture_exception(e)
    raise
  end
end
```

### 5. Generator Service

```ruby
# app/services/syllabus_generator_service.rb
class SyllabusGeneratorService
  SECTIONS = [
    { type: :general_info, position: 1, requires_llm: false },
    { type: :summary, position: 2, requires_llm: true },
    { type: :competency_unit, position: 3, requires_llm: true },
    { type: :capabilities, position: 4, requires_llm: true },
    { type: :weekly_schedule, position: 5, requires_llm: true },
    { type: :methodology, position: 6, requires_llm: true },
    { type: :resources, position: 7, requires_llm: true },
    { type: :evaluation, position: 8, requires_llm: true }
  ].freeze

  def initialize(syllabus)
    @syllabus = syllabus
    @teaching_assignment = syllabus.teaching_assignment
    @didactic_unit = @teaching_assignment.didactic_unit
    @modular_certification = @didactic_unit.modular_certification
    @curriculum_plan = @didactic_unit.curriculum_plan
    @academic_program = @curriculum_plan.academic_program
  end

  def generate
    @syllabus.update!(status: :generating)
    create_section_placeholders
    broadcast_status("Iniciando generación del sílabo...")

    SECTIONS.each do |section_config|
      generate_section(section_config)
    end

    @syllabus.update!(status: :completed, completed_at: Time.current)
    broadcast_status("¡Sílabo generado exitosamente!")
  end

  private

  def create_section_placeholders
    SECTIONS.each do |config|
      @syllabus.syllabus_sections.find_or_create_by!(section_type: config[:type]) do |s|
        s.position = config[:position]
        s.status = :pending
      end
    end
  end

  def generate_section(config)
    section = @syllabus.syllabus_sections.find_by!(section_type: config[:type])
    section.update!(status: :generating)
    broadcast_section_status(section, "Generando #{section_title(config[:type])}...")

    content = if config[:requires_llm]
      generate_with_llm(config[:type])
    else
      generate_static_content(config[:type])
    end

    section.update!(content: content, status: :completed, generated_at: Time.current)
    broadcast_section_update(section)
  rescue => e
    section.update!(status: :error, error_message: e.message)
    broadcast_section_error(section, e.message)
  end

  def generate_with_llm(section_type)
    prompt = build_prompt(section_type)

    RubyLLM.chat(
      model: "gpt-4o-mini",
      messages: [{ role: "user", content: prompt }]
    ).content
  end

  def build_prompt(section_type)
    # Returns specific prompt for each section type
    # See Prompts section below
  end

  def broadcast_status(message)
    SyllabusChannel.broadcast_to(@syllabus, {
      type: "status",
      message: message
    })
  end

  def broadcast_section_status(section, message)
    SyllabusChannel.broadcast_to(@syllabus, {
      type: "section_status",
      section_id: section.id,
      section_type: section.section_type,
      status: section.status,
      message: message
    })
  end

  def broadcast_section_update(section)
    SyllabusChannel.broadcast_to(@syllabus, {
      type: "section_update",
      section_id: section.id,
      section_type: section.section_type,
      content: section.content,
      status: "completed"
    })
  end
end
```

### 6. Weekly Schedule Generator

```ruby
# app/services/syllabus/weekly_schedule_generator.rb
module Syllabus
  class WeeklyScheduleGenerator
    def initialize(syllabus, llm_client)
      @syllabus = syllabus
      @llm_client = llm_client
      @indicators = @syllabus.teaching_assignment.didactic_unit.indicators
    end

    def generate
      distribute_indicators
      generate_weeks
    end

    private

    def distribute_indicators
      # Distribute indicators across 16 weeks proportionally
      @indicator_distribution = {}
      indicators_per_week = (@indicators.size / 16.0).ceil

      @indicators.each_with_index do |indicator, index|
        week_number = (index / indicators_per_week) + 1
        week_number = 16 if week_number > 16
        @indicator_distribution[week_number] ||= []
        @indicator_distribution[week_number] << indicator
      end
    end

    def generate_weeks
      start_date = @syllabus.start_date

      # Generate 16 regular weeks
      (1..16).each do |week_num|
        week_start = start_date + ((week_num - 1) * 7).days
        week_end = week_start + 6.days
        indicators = @indicator_distribution[week_num] || []

        content = generate_week_content(week_num, indicators)

        @syllabus.syllabus_weeks.create!(
          week_number: week_num,
          week_type: :regular,
          start_date: week_start,
          end_date: week_end,
          capacity_indicator: indicators.map { |i| i["description"] }.join("; "),
          learning_session: content[:learning_session],
          content_description: content[:content],
          session_indicators: content[:session_indicators],
          evaluation_instrument: content[:evaluation_instrument]
        )

        broadcast_week_update(week_num)
      end

      # Week 17: Recovery Process
      generate_recovery_week(17, :recovery_process, start_date + 112.days)

      # Week 18: Recovery Evaluation
      generate_recovery_week(18, :recovery_evaluation, start_date + 119.days)
    end

    def generate_week_content(week_num, indicators)
      prompt = build_week_prompt(week_num, indicators)
      response = @llm_client.chat(prompt)
      parse_week_response(response)
    end

    def generate_recovery_week(week_num, week_type, start_date)
      @syllabus.syllabus_weeks.create!(
        week_number: week_num,
        week_type: week_type,
        start_date: start_date,
        end_date: start_date + 6.days,
        capacity_indicator: week_type == :recovery_process ?
          "Proceso de recuperación" : "Evaluación de recuperación",
        learning_session: week_type == :recovery_process ?
          "Reforzamiento y nivelación" : "Evaluación de recuperación",
        content_description: week_type == :recovery_process ?
          "Revisión de contenidos con dificultades identificadas" :
          "Evaluación integral de competencias no logradas",
        session_indicators: week_type == :recovery_process ?
          "Identifica áreas de mejora y aplica estrategias de reforzamiento" :
          "Demuestra logro de competencias en evaluación de recuperación",
        evaluation_instrument: week_type == :recovery_process ?
          "Rúbrica de seguimiento" : "Prueba de recuperación"
      )
    end
  end
end
```

## Data Models

### Database Schema

```ruby
# db/migrate/XXXXXX_create_syllabuses.rb
class CreateSyllabuses < ActiveRecord::Migration[8.1]
  def change
    create_table :syllabuses do |t|
      t.references :teaching_assignment, null: false, foreign_key: true, index: { unique: true }
      t.date :start_date, null: false
      t.text :academic_approach  # Optional long text field for approach description
      t.integer :status, default: 0, null: false
      t.string :llm_model
      t.integer :generation_duration_seconds
      t.datetime :completed_at

      t.timestamps
    end
  end
end

# db/migrate/XXXXXX_create_syllabus_sections.rb
class CreateSyllabusSections < ActiveRecord::Migration[8.1]
  def change
    create_table :syllabus_sections do |t|
      t.references :syllabus, null: false, foreign_key: true
      t.integer :section_type, null: false
      t.integer :position, null: false
      t.integer :status, default: 0, null: false
      t.text :content
      t.text :error_message
      t.datetime :generated_at
      t.datetime :edited_at

      t.timestamps
    end

    add_index :syllabus_sections, [:syllabus_id, :section_type], unique: true
    add_index :syllabus_sections, [:syllabus_id, :position]
  end
end

# db/migrate/XXXXXX_create_syllabus_weeks.rb
class CreateSyllabusWeeks < ActiveRecord::Migration[8.1]
  def change
    create_table :syllabus_weeks do |t|
      t.references :syllabus, null: false, foreign_key: true
      t.integer :week_number, null: false
      t.integer :week_type, default: 0, null: false
      t.date :start_date, null: false
      t.date :end_date, null: false
      t.text :capacity_indicator
      t.string :learning_session
      t.text :content_description
      t.text :session_indicators
      t.string :evaluation_instrument
      t.datetime :edited_at

      t.timestamps
    end

    add_index :syllabus_weeks, [:syllabus_id, :week_number], unique: true
  end
end
```

### Entity Relationship Diagram

```mermaid
erDiagram
    TeachingAssignment ||--o| Syllabus : has
    Syllabus ||--|{ SyllabusSection : contains
    Syllabus ||--|{ SyllabusWeek : contains

    Syllabus {
        bigint id PK
        bigint teaching_assignment_id FK
        date start_date
        text academic_approach "Optional - detailed description"
        integer status
        string llm_model
        integer generation_duration_seconds
        datetime completed_at
    }

    SyllabusSection {
        bigint id PK
        bigint syllabus_id FK
        integer section_type
        integer position
        integer status
        text content
        text error_message
        datetime generated_at
        datetime edited_at
    }

    SyllabusWeek {
        bigint id PK
        bigint syllabus_id FK
        integer week_number
        integer week_type
        date start_date
        date end_date
        text capacity_indicator
        string learning_session
        text content_description
        text session_indicators
        string evaluation_instrument
        datetime edited_at
    }
```

## Error Handling

### LLM Failures
- Each section is generated independently; failure in one doesn't block others
- Failed sections show "Error" status with retry button
- Retry triggers regeneration of only the failed section
- After 3 consecutive failures, mark syllabus as failed and notify user

### WebSocket Disconnection
- Client auto-reconnects using ActionCable's built-in reconnection
- On reconnect, fetch current syllabus state via HTTP
- Display "Reconectando..." message during disconnection

### Validation Errors
- Modal form validates start_date and academic_approach client-side
- Server validates minimum 20 characters for academic_approach
- Display inline errors in modal without closing it

### Timeout Handling
- Set 60-second timeout per LLM call
- If timeout, mark section as error and allow retry
- Total generation timeout: 10 minutes

## Testing Strategy

### Unit Tests
- Model validations for Syllabus, SyllabusSection, SyllabusWeek
- Service methods for content generation
- Prompt building logic

### Integration Tests
- Full generation flow with mocked LLM responses
- ActionCable broadcast verification
- Section update and editing

### System Tests
- Modal interaction and form submission
- Real-time UI updates via WebSocket
- Print view rendering

## UI Components

### Generation Modal
```erb
<%# app/views/app/syllabus/_generation_modal.html.erb %>
<%= render "components/modal",
    id: "syllabus-generation-modal",
    title: "Generar Sílabo",
    size: :md do %>
  <%= form_with model: [@course, Syllabus.new],
      url: app_course_syllabus_path(@course),
      data: { turbo_frame: "_top" } do |f| %>

    <div class="space-y-4">
      <%= render "components/forms/input",
          form: f,
          field: :start_date,
          type: :date,
          label: "Fecha de inicio",
          value: @course.academic_period.start_date,
          required: true %>

      <%= render "components/forms/textarea",
          form: f,
          field: :academic_approach,
          label: "Enfoque del período académico (opcional)",
          placeholder: "Describe cómo enfocarás este curso: metodología preferida, énfasis en ciertos temas, proyectos especiales, vinculación con la industria, etc.",
          rows: 6,
          hint: "Opcional - ayuda a personalizar el sílabo generado" %>
    </div>

    <div class="mt-6 flex justify-end gap-3">
      <button type="button"
              data-action="click->modal#close"
              class="<%= button_classes(variant: :ghost) %>">
        Cancelar
      </button>
      <%= f.submit "Comenzar a generar",
          class: button_classes(variant: :primary) %>
    </div>
  <% end %>
<% end %>
```

### Syllabus View with Real-time Updates
```erb
<%# app/views/app/syllabus/show.html.erb %>
<div data-controller="syllabus"
     data-syllabus-id-value="<%= @syllabus.id %>"
     data-syllabus-status-value="<%= @syllabus.status %>">

  <%# Status Banner %>
  <div data-syllabus-target="statusBanner"
       class="<%= 'hidden' if @syllabus.completed? %>">
    <div class="bg-purple-50 border border-purple-200 rounded-lg p-4 mb-6">
      <div class="flex items-center gap-3">
        <div class="animate-spin w-5 h-5 border-2 border-purple-600 border-t-transparent rounded-full"></div>
        <span data-syllabus-target="statusMessage" class="text-purple-700">
          Generando sílabo...
        </span>
      </div>
    </div>
  </div>

  <%# Sections %>
  <div class="space-y-6">
    <% @syllabus.syllabus_sections.order(:position).each do |section| %>
      <%= render "app/syllabus/section", section: section %>
    <% end %>
  </div>

  <%# Weekly Schedule Table %>
  <div class="mt-8">
    <h2 class="text-lg font-semibold mb-4">V. Programación Semanal</h2>
    <div class="overflow-x-auto">
      <table class="min-w-full divide-y divide-neutral-200">
        <thead class="bg-neutral-50">
          <tr>
            <th class="px-4 py-3 text-left text-xs font-medium text-neutral-500 uppercase">Semana</th>
            <th class="px-4 py-3 text-left text-xs font-medium text-neutral-500 uppercase">Fecha</th>
            <th class="px-4 py-3 text-left text-xs font-medium text-neutral-500 uppercase">Indicador de Logro</th>
            <th class="px-4 py-3 text-left text-xs font-medium text-neutral-500 uppercase">Sesión</th>
            <th class="px-4 py-3 text-left text-xs font-medium text-neutral-500 uppercase">Contenido</th>
            <th class="px-4 py-3 text-left text-xs font-medium text-neutral-500 uppercase">Indicadores de Sesión</th>
            <th class="px-4 py-3 text-left text-xs font-medium text-neutral-500 uppercase">Instrumento</th>
          </tr>
        </thead>
        <tbody data-syllabus-target="weeksTable" class="divide-y divide-neutral-200">
          <% @syllabus.syllabus_weeks.order(:week_number).each do |week| %>
            <%= render "app/syllabus/week_row", week: week %>
          <% end %>
        </tbody>
      </table>
    </div>
  </div>
</div>
```

### Stimulus Controller for Real-time Updates
```javascript
// app/javascript/controllers/syllabus_controller.js
import { Controller } from "@hotwired/stimulus"
import { createConsumer } from "@rails/actioncable"

export default class extends Controller {
  static targets = ["statusBanner", "statusMessage", "weeksTable"]
  static values = { id: Number, status: String }

  connect() {
    if (this.statusValue !== "completed") {
      this.subscribeToChannel()
    }
  }

  disconnect() {
    if (this.subscription) {
      this.subscription.unsubscribe()
    }
  }

  subscribeToChannel() {
    this.subscription = createConsumer().subscriptions.create(
      { channel: "SyllabusChannel", syllabus_id: this.idValue },
      {
        received: (data) => this.handleUpdate(data)
      }
    )
  }

  handleUpdate(data) {
    switch (data.type) {
      case "status":
        this.updateStatus(data.message)
        break
      case "section_status":
        this.updateSectionStatus(data)
        break
      case "section_update":
        this.updateSectionContent(data)
        break
      case "week_update":
        this.addWeekRow(data)
        break
      case "completed":
        this.handleCompleted()
        break
    }
  }

  updateStatus(message) {
    this.statusMessageTarget.textContent = message
  }

  updateSectionStatus(data) {
    const section = document.querySelector(`[data-section-id="${data.section_id}"]`)
    if (section) {
      const statusEl = section.querySelector("[data-section-status]")
      statusEl.textContent = data.message
      statusEl.className = this.statusClass(data.status)
    }
  }

  updateSectionContent(data) {
    const section = document.querySelector(`[data-section-id="${data.section_id}"]`)
    if (section) {
      const contentEl = section.querySelector("[data-section-content]")
      contentEl.innerHTML = data.content
      section.querySelector("[data-section-status]").classList.add("hidden")
    }
  }

  handleCompleted() {
    this.statusBannerTarget.classList.add("hidden")
    this.subscription.unsubscribe()
  }
}
```

## LLM Prompts

### Sumilla Prompt
```
Genera una sumilla académica para el siguiente curso:

Curso: {didactic_unit.name}
Programa: {academic_program.name}
Módulo: {modular_certification.name}
Descripción de capacidad: {didactic_unit.capacity_description}
Indicadores: {didactic_unit.indicators}
Enfoque del docente: {syllabus.academic_approach}

Requisitos:
- Extensión: 150-250 palabras
- Idioma: Español formal académico
- Incluir: objetivos, contenidos principales, metodología general
- No incluir: listas con viñetas, títulos de sección
```

### Weekly Content Prompt
```
Genera el contenido para la Semana {week_number} del curso:

Curso: {didactic_unit.name}
Indicadores de capacidad para esta semana: {indicators}
Horas teóricas: {theoretical_hours}
Horas prácticas: {practical_hours}
Tipo de capacidad: {capacity_type}

Genera en formato JSON:
{
  "learning_session": "Título de la sesión de aprendizaje",
  "content": "Descripción del contenido a desarrollar",
  "session_indicators": "Indicadores de logro específicos de la sesión",
  "evaluation_instrument": "Instrumento de evaluación sugerido"
}

Requisitos:
- Contenido alineado con los indicadores
- Sesión práctica si hay horas prácticas
- Instrumento de evaluación apropiado al tipo de capacidad
```

## Dependencies

### New Gems Required
```ruby
# Gemfile
gem "ruby_llm"  # LLM integration
```

### Configuration
```ruby
# config/initializers/ruby_llm.rb
RubyLLM.configure do |config|
  config.openai_api_key = ENV["OPENAI_API_KEY"]
  config.default_model = "gpt-4o-mini"
  config.request_timeout = 60
end
```

### Environment Variables
```
OPENAI_API_KEY=sk-...
```

## Routes

```ruby
# config/routes.rb
namespace :app do
  resources :courses do
    resource :syllabus, only: [:show, :new, :create] do
      post :regenerate
      patch "sections/:id", to: "syllabus#update_section", as: :update_section
    end
  end
end
```

## Performance Considerations

- LLM calls are made sequentially to avoid rate limiting
- Each section is saved immediately after generation
- WebSocket broadcasts are throttled to prevent UI flooding
- Weekly schedule generation is batched (4 weeks at a time)
- Print CSS uses `@media print` for efficient rendering
