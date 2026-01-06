# Design Document: Teacher Course Management

## Overview

Este documento describe el diseño técnico para el feature de gestión de cursos para profesores en Aurora16. El feature permite a los usuarios crear cursos mediante un wizard paso a paso y navegar rápidamente entre sus cursos activos.

El diseño sigue el estilo Neo-Academia Institucional con paleta slate/black para elementos institucionales y purple exclusivamente para features de IA.

## Architecture

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        App Namespace                             │
├─────────────────────────────────────────────────────────────────┤
│  Routes: /app/courses/*                                          │
│                                                                  │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────────┐  │
│  │   Dashboard  │  │    Wizard    │  │    Course Show       │  │
│  │   Controller │  │   Controller │  │    Controller        │  │
│  └──────────────┘  └──────────────┘  └──────────────────────┘  │
│         │                 │                    │                 │
│         ▼                 ▼                    ▼                 │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │                    CourseService                         │   │
│  │  - list_user_courses(user)                              │   │
│  │  - create_course(user, organization, period, unit)      │   │
│  │  - available_organizations                               │   │
│  │  - active_periods_for(organization)                     │   │
│  │  - available_units_for(period)                          │   │
│  └─────────────────────────────────────────────────────────┘   │
│                              │                                   │
│                              ▼                                   │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │                      Models                              │   │
│  │  TeachingAssignment ←→ CourseOffering ←→ AcademicPeriod │   │
│  │         ↓                    ↓                ↓          │   │
│  │       User            DidacticUnit      Organization     │   │
│  └─────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
```

### Request Flow

1. Usuario accede a `/app` → Dashboard muestra lista de cursos
2. Usuario inicia wizard → `/app/courses/new` con pasos en sesión
3. Wizard completo → Crea CourseOffering + TeachingAssignment
4. Redirección a `/app/courses/:id` → Vista del curso

## Components and Interfaces

### Controllers

#### App::CoursesController

```ruby
# app/controllers/app/courses_controller.rb
module App
  class CoursesController < BaseController
    # GET /app/courses
    def index
      @active_courses = current_user_courses.active
      @finished_courses = current_user_courses.finished
    end

    # GET /app/courses/:id
    def show
      @course = current_user_course(params[:id])
    end

    # GET /app/courses/new
    def new
      @wizard_step = params[:step]&.to_i || 1
      load_wizard_data
    end

    # POST /app/courses
    def create
      result = CourseService.create_course(
        user: current_user,
        organization_id: params[:organization_id],
        academic_period_id: params[:academic_period_id],
        didactic_unit_id: params[:didactic_unit_id]
      )

      if result.success?
        redirect_to app_course_path(result.course)
      else
        redirect_to new_app_course_path, alert: result.error
      end
    end

    private

    def current_user_courses
      CourseService.list_user_courses(current_user)
    end

    def current_user_course(id)
      current_user_courses.find(id)
    end

    def load_wizard_data
      case @wizard_step
      when 1
        @organizations = Organization.all.with_attached_logo
      when 2
        @organization = Organization.find(session[:wizard_organization_id])
        @periods = @organization.academic_periods.active_periods
      when 3
        @period = AcademicPeriod.find(session[:wizard_period_id])
        @units = DidacticUnit.available_for_period(@period)
      end
    end
  end
end
```

### Services

#### CourseService

```ruby
# app/services/course_service.rb
class CourseService
  class Result
    attr_reader :course, :error

    def initialize(success:, course: nil, error: nil)
      @success = success
      @course = course
      @error = error
    end

    def success?
      @success
    end
  end

  class << self
    def list_user_courses(user)
      TeachingAssignment
        .for_user(user.id)
        .includes(course_offering: [:academic_period, :didactic_unit])
    end

    def create_course(user:, organization_id:, academic_period_id:, didactic_unit_id:)
      ActiveRecord::Base.transaction do
        # Crear o encontrar CourseOffering
        course_offering = find_or_create_course_offering(
          academic_period_id: academic_period_id,
          didactic_unit_id: didactic_unit_id
        )

        # Crear TeachingAssignment
        teaching_assignment = TeachingAssignment.create!(
          user: user,
          course_offering: course_offering
        )

        Result.new(success: true, course: teaching_assignment)
      end
    rescue ActiveRecord::RecordInvalid => e
      Result.new(success: false, error: e.message)
    end

    def available_organizations
      Organization.all.with_attached_logo.order(:name)
    end

    def active_periods_for(organization)
      organization.academic_periods.active_periods.recent_first
    end

    def available_units_for(period)
      # Unidades didácticas de planes curriculares de la organización
      DidacticUnit
        .joins(curriculum_plan: :academic_program)
        .where(academic_programs: { organization_id: period.organization_id })
    end

    private

    def find_or_create_course_offering(academic_period_id:, didactic_unit_id:)
      CourseOffering.find_or_create_by!(
        academic_period_id: academic_period_id,
        didactic_unit_id: didactic_unit_id,
        section_code: generate_section_code
      )
    end

    def generate_section_code
      "SEC-#{SecureRandom.alphanumeric(4).upcase}"
    end
  end
end
```

### Views Structure

```
app/views/app/
├── courses/
│   ├── index.html.erb          # Dashboard con lista de cursos
│   ├── show.html.erb           # Vista detalle del curso
│   ├── new.html.erb            # Wizard container
│   └── _wizard/
│       ├── _step_1_organization.html.erb
│       ├── _step_2_period.html.erb
│       ├── _step_3_unit.html.erb
│       └── _progress.html.erb
├── shared/
│   ├── _navigation.html.erb    # Actualizar con dropdown de cursos
│   ├── _course_switcher.html.erb  # Dropdown para cambiar curso
│   └── _empty_state.html.erb
```

### Routes

```ruby
# config/routes.rb (dentro del namespace :app)
namespace :app do
  root to: "dashboard#index"

  resources :courses, only: [:index, :show, :new, :create] do
    collection do
      post :set_wizard_step  # Para guardar selecciones del wizard
    end
  end
end
```

## Data Models

### Existing Models (No Changes Required)

Los modelos existentes ya soportan la funcionalidad requerida:

- **TeachingAssignment**: Vincula User con CourseOffering
- **CourseOffering**: Representa la oferta de curso (periodo + unidad didáctica)
- **AcademicPeriod**: Tiene status enum (planned, active, finished)
- **DidacticUnit**: Contenido curricular base
- **Organization**: Institución con logo

### Model Extensions

```ruby
# app/models/teaching_assignment.rb (extensiones)
class TeachingAssignment < ApplicationRecord
  # Scopes adicionales
  scope :active, -> {
    joins(:course_offering)
      .joins("INNER JOIN academic_periods ON academic_periods.id = course_offerings.academic_period_id")
      .where(academic_periods: { status: :active })
  }

  scope :finished, -> {
    joins(:course_offering)
      .joins("INNER JOIN academic_periods ON academic_periods.id = course_offerings.academic_period_id")
      .where(academic_periods: { status: :finished })
  }

  # Delegations para acceso fácil
  delegate :organization, :didactic_unit, :academic_period, to: :course_offering
  delegate :name, to: :organization, prefix: true
  delegate :name, to: :didactic_unit, prefix: true
  delegate :name, to: :academic_period, prefix: true

  # Helper methods
  def active?
    academic_period&.active?
  end

  def finished?
    academic_period&.finished?
  end

  def display_name
    didactic_unit_name
  end
end
```

## UI Components

### Wizard Progress Component

```erb
<%# app/views/app/courses/_wizard/_progress.html.erb %>
<%# Pasos verticales con progreso visual %>
<div class="flex flex-col space-y-4">
  <% [
    { step: 1, label: "Organización" },
    { step: 2, label: "Periodo Académico" },
    { step: 3, label: "Unidad Didáctica" }
  ].each do |item| %>
    <div class="flex items-center space-x-3">
      <div class="<%= wizard_step_circle_classes(item[:step], current_step) %>">
        <%= item[:step] %>
      </div>
      <span class="<%= wizard_step_label_classes(item[:step], current_step) %>">
        <%= item[:label] %>
      </span>
    </div>
    <% unless item[:step] == 3 %>
      <div class="ml-4 w-0.5 h-8 <%= item[:step] < current_step ? 'bg-slate-900' : 'bg-slate-200' %>"></div>
    <% end %>
  <% end %>
</div>
```

### Course Card Component

```erb
<%# app/views/app/courses/_course_card.html.erb %>
<div class="<%= card_classes(padding: :lg, shadow: :md, border: true) %> hover:shadow-lg transition-shadow">
  <div class="flex items-start justify-between">
    <div class="flex items-center space-x-4">
      <%# Logo de organización %>
      <div class="w-12 h-12 rounded-lg overflow-hidden bg-slate-100 flex-shrink-0">
        <% if course.organization.logo.attached? %>
          <%= image_tag course.organization.logo, class: "w-full h-full object-cover" %>
        <% else %>
          <div class="w-full h-full flex items-center justify-center text-slate-400">
            <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 21V5a2 2 0 00-2-2H7a2 2 0 00-2 2v16m14 0h2m-2 0h-5m-9 0H3m2 0h5M9 7h1m-1 4h1m4-4h1m-1 4h1m-5 10v-5a1 1 0 011-1h2a1 1 0 011 1v5m-4 0h4"></path>
            </svg>
          </div>
        <% end %>
      </div>

      <div>
        <h3 class="<%= heading_classes(level: 4, serif: true) %>">
          <%= course.didactic_unit_name %>
        </h3>
        <p class="text-sm text-slate-600 mt-1">
          <%= course.organization_name %> · <%= course.academic_period_name %>
        </p>
      </div>
    </div>

    <%# Badge de estado %>
    <span class="<%= course.active? ? badge_classes(variant: :success) : badge_classes(variant: :default) %>">
      <%= course.active? ? "Activo" : "Finalizado" %>
    </span>
  </div>

  <%= link_to app_course_path(course), class: "absolute inset-0" do %>
    <span class="sr-only">Ver curso <%= course.display_name %></span>
  <% end %>
</div>
```

### Course Switcher Dropdown

```erb
<%# app/views/app/shared/_course_switcher.html.erb %>
<%# Solo visible cuando el usuario está dentro de un curso %>
<% if @current_course.present? %>
  <div class="relative" data-controller="dropdown">
    <button class="flex items-center space-x-2 px-3 py-2 rounded-lg hover:bg-slate-100 transition-colors"
            data-action="click->dropdown#toggle">
      <span class="text-sm font-medium text-slate-700 max-w-[200px] truncate">
        <%= @current_course.display_name %>
      </span>
      <svg class="w-4 h-4 text-slate-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
      </svg>
    </button>

    <div class="absolute left-0 mt-2 w-72 bg-white rounded-lg shadow-lg border border-slate-200 py-1 hidden"
         data-dropdown-target="menu">
      <div class="px-3 py-2 border-b border-slate-100">
        <p class="text-xs font-medium text-slate-500 uppercase tracking-wider">Mis Cursos Activos</p>
      </div>

      <% @active_courses.each do |course| %>
        <%= link_to app_course_path(course),
            class: "block px-3 py-2 hover:bg-slate-50 #{course.id == @current_course.id ? 'bg-slate-50' : ''}" do %>
          <div class="flex items-center space-x-3">
            <div class="w-8 h-8 rounded bg-slate-100 flex-shrink-0 overflow-hidden">
              <% if course.organization.logo.attached? %>
                <%= image_tag course.organization.logo, class: "w-full h-full object-cover" %>
              <% end %>
            </div>
            <div class="flex-1 min-w-0">
              <p class="text-sm font-medium text-slate-900 truncate">
                <%= course.didactic_unit_name %>
              </p>
              <p class="text-xs text-slate-500 truncate">
                <%= course.organization_name %>
              </p>
            </div>
            <% if course.id == @current_course.id %>
              <svg class="w-4 h-4 text-slate-900" fill="currentColor" viewBox="0 0 20 20">
                <path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd"></path>
              </svg>
            <% end %>
          </div>
        <% end %>
      <% end %>

      <div class="border-t border-slate-100 mt-1 pt-1">
        <%= link_to app_courses_path, class: "block px-3 py-2 text-sm text-slate-600 hover:bg-slate-50" do %>
          Ver todos los cursos
        <% end %>
      </div>
    </div>
  </div>
<% end %>
```

### Empty State Component

```erb
<%# app/views/app/shared/_empty_state.html.erb %>
<div class="text-center py-16">
  <div class="mx-auto w-24 h-24 bg-slate-100 rounded-full flex items-center justify-center mb-6">
    <svg class="w-12 h-12 text-slate-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.747 0 3.332.477 4.5 1.253v13C19.832 18.477 18.247 18 16.5 18c-1.746 0-3.332.477-4.5 1.253"></path>
    </svg>
  </div>

  <h2 class="<%= heading_classes(level: 3, serif: true) %> mb-2">
    Aún no tienes cursos
  </h2>
  <p class="text-slate-600 mb-8 max-w-md mx-auto">
    Crea tu primer curso para comenzar a planificar tus sesiones de aprendizaje con asistencia inteligente.
  </p>

  <%= link_to new_app_course_path, class: button_classes(variant: :primary, size: :lg) do %>
    <svg class="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4v16m8-8H4"></path>
    </svg>
    Crear mi primer curso
  <% end %>
</div>
```

## Error Handling

### Wizard Validation Errors

| Scenario | Message | Action |
|----------|---------|--------|
| No organizations exist | "No hay organizaciones disponibles en el sistema" | Show info message, disable next |
| No active periods | "Esta organización no tiene periodos académicos activos" | Show warning, allow back |
| No available units | "No hay unidades didácticas disponibles para este periodo" | Show warning, allow back |
| User already has course | "Ya tienes un curso para esta unidad didáctica en este periodo" | Show error, suggest existing |

### Service Layer Errors

```ruby
# Manejo de errores en CourseService
class CourseService
  class CourseCreationError < StandardError; end
  class DuplicateCourseError < CourseCreationError; end
  class InvalidPeriodError < CourseCreationError; end

  def self.create_course(...)
    # Validaciones previas
    raise InvalidPeriodError unless period.active?
    raise DuplicateCourseError if user_has_course?(user, period, unit)

    # ... creación
  rescue ActiveRecord::RecordInvalid => e
    Result.new(success: false, error: translate_error(e))
  end
end
```

## Testing Strategy

### Unit Tests

1. **CourseService**
   - `list_user_courses` returns correct courses for user
   - `create_course` creates CourseOffering and TeachingAssignment
   - `create_course` fails gracefully with invalid data
   - `active_periods_for` returns only active periods

2. **TeachingAssignment Model**
   - `active` scope returns only courses in active periods
   - `finished` scope returns only courses in finished periods
   - Delegations work correctly

### Integration Tests

1. **Wizard Flow**
   - Complete wizard creates course successfully
   - Back navigation preserves selections
   - Validation messages appear correctly

2. **Course Navigation**
   - Course switcher shows active courses
   - Current course is highlighted
   - Navigation works correctly

### System Tests

1. **User Journey**
   - New user sees empty state
   - User creates first course via wizard
   - User navigates between courses
   - User views course details

## Mermaid Diagrams

### Wizard Flow

```mermaid
stateDiagram-v2
    [*] --> Step1: Iniciar Wizard

    Step1: Paso 1 - Organización
    Step2: Paso 2 - Periodo
    Step3: Paso 3 - Unidad Didáctica

    Step1 --> Step2: Seleccionar Org
    Step2 --> Step1: Volver
    Step2 --> Step3: Seleccionar Periodo
    Step3 --> Step2: Volver
    Step3 --> CourseCreated: Confirmar

    CourseCreated --> [*]: Redirect a Show
```

### Data Flow

```mermaid
flowchart TD
    A[Usuario] --> B[Dashboard]
    B --> C{¿Tiene cursos?}
    C -->|No| D[Empty State]
    C -->|Sí| E[Lista de Cursos]

    D --> F[Wizard]
    E --> G[Course Show]

    F --> H[Paso 1: Org]
    H --> I[Paso 2: Periodo]
    I --> J[Paso 3: Unidad]
    J --> K[CourseService.create]
    K --> G

    G --> L[Course Switcher]
    L --> G
```

### Component Hierarchy

```mermaid
graph TD
    A[App Layout] --> B[Navigation]
    B --> C[Course Switcher]

    A --> D[Dashboard View]
    D --> E[Active Courses Section]
    D --> F[Finished Courses Section]
    D --> G[Empty State]

    E --> H[Course Card]
    F --> H

    A --> I[Wizard View]
    I --> J[Progress Indicator]
    I --> K[Step Content]

    A --> L[Course Show View]
    L --> M[Course Header]
    L --> N[Course Content]
