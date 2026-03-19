# Design Document

## Overview

Este documento describe el diseño técnico para implementar la asignación de coordinadores académicos a programas académicos en Aurora16. La solución se integra en la gestión existente de programas académicos (Admin::CurriculumManagement::AcademicProgramsController) sin alterar las capacidades ya implementadas.

**Decisiones clave:**
- Relación 1:1 entre coordinador y programa (un coordinador solo puede estar asignado a un programa a la vez)
- Asignación opcional (programas pueden no tener coordinador)
- Validación a nivel de modelo con mensajes informativos
- Integración en formularios y vistas existentes
- Uso del design system Aurora16 para consistencia visual

## Architecture

### Database Schema

```ruby
# Migration: add_coordinator_to_academic_programs
class AddCoordinatorToAcademicPrograms < ActiveRecord::Migration[8.1]
  def change
    add_reference :academic_programs, :coordinator, foreign_key: { to_table: :users }, null: true
    add_index :academic_programs, :coordinator_id, unique: true, where: "coordinator_id IS NOT NULL"
  end
end
```

**Rationale:**
- `coordinator_id` es nullable para permitir programas sin coordinador
- Índice único parcial (where coordinator_id IS NOT NULL) garantiza que un coordinador solo esté asignado a un programa
- Foreign key a users table con on_delete: nullify para mantener integridad referencial

### Model Relationships

```
User (coordinator role)
  └── has_one :coordinated_program (class_name: "AcademicProgram", foreign_key: :coordinator_id)

AcademicProgram
  └── belongs_to :coordinator (class_name: "User", optional: true)
```

## Components and Interfaces

### 1. Model: AcademicProgram

**Ubicación:** `app/models/academic_program.rb`

**Cambios:**
```ruby
class AcademicProgram < ApplicationRecord
  # Existing associations
  belongs_to :organization
  has_many :curriculum_plans, dependent: :restrict_with_error

  # New association
  belongs_to :coordinator, class_name: "User", optional: true

  # Existing validations
  validates :name, presence: true
  validates :code, presence: true, uniqueness: true
  validates :organization, presence: true

  # New validations
  validates :coordinator_id, uniqueness: {
    message: ->(object, data) do
      if object.coordinator_id.present?
        existing_program = AcademicProgram.where(coordinator_id: object.coordinator_id)
                                          .where.not(id: object.id)
                                          .first
        if existing_program
          "ya está asignado al programa '#{existing_program.name}'"
        else
          "ya está asignado a otro programa"
        end
      end
    end
  }, allow_nil: true

  validate :coordinator_must_have_coordinator_role, if: :coordinator_id?

  # Existing scopes
  scope :active, -> { where(active: true) }
  scope :by_organization, ->(org_id) { where(organization_id: org_id) }

  # New scopes
  scope :with_coordinator, -> { where.not(coordinator_id: nil) }
  scope :without_coordinator, -> { where(coordinator_id: nil) }

  # Existing methods
  def specific_competencies
    super || []
  end

  def employability_competencies
    super || []
  end

  def performance_scopes
    super || []
  end

  # New methods
  def has_coordinator?
    coordinator_id.present?
  end

  def coordinator_name
    coordinator&.full_name || coordinator&.display_name
  end

  def coordinator_email
    coordinator&.email
  end

  private

  def coordinator_must_have_coordinator_role
    if coordinator && !coordinator.coordinator?
      errors.add(:coordinator_id, "debe ser un usuario con rol de coordinador")
    end
  end
end
```

**Rationale:**
- Validación personalizada con mensaje dinámico que incluye el nombre del programa conflictivo
- Validación de rol para garantizar que solo coordinadores puedan ser asignados
- Métodos helper para acceso conveniente a datos del coordinador
- Scopes para queries comunes

### 2. Model: User

**Ubicación:** `app/models/user.rb`

**Cambios:**
```ruby
class User < ApplicationRecord
  # Existing associations
  has_many :teaching_assignments, dependent: :destroy
  has_many :payments, dependent: :destroy
  belongs_to :last_active_course, class_name: "TeachingAssignment", optional: true

  # New association
  has_one :coordinated_program, class_name: "AcademicProgram",
          foreign_key: :coordinator_id, dependent: :nullify

  # Existing scopes
  scope :admins, -> { where(admin: true) }
  scope :non_admins, -> { where(admin: false) }
  scope :coordinators, -> { where(admin: false, role: :coordinator) }
  scope :profesores, -> { where(admin: false, role: :profesor) }

  # New scopes
  scope :coordinators_with_program, -> { coordinators.joins(:coordinated_program) }
  scope :coordinators_without_program, -> { coordinators.left_joins(:coordinated_program)
                                                        .where(academic_programs: { id: nil }) }

  # New methods
  def has_coordinated_program?
    coordinated_program.present?
  end

  def coordinated_program_name
    coordinated_program&.name
  end
end
```

**Rationale:**
- Asociación inversa para facilitar queries bidireccionales
- dependent: :nullify para mantener integridad al eliminar usuarios
- Scopes para filtrar coordinadores con/sin programa asignado
- Métodos helper para acceso conveniente

### 3. Controller: Admin::CurriculumManagement::AcademicProgramsController

**Ubicación:** `app/controllers/admin/curriculum_management/academic_programs_controller.rb`

**Cambios:**
```ruby
module Admin
  module CurriculumManagement
    class AcademicProgramsController < BaseController
      before_action :set_academic_program, only: [:show, :edit, :update, :destroy]
      before_action :load_coordinators, only: [:new, :edit, :create, :update]

      def index
        @programs_by_organization = Organization.includes(academic_programs: :coordinator)
                                                .order(:name)
                                                .map { |org| [org, org.academic_programs.order(:name)] }
                                                .to_h
      end

      # Existing actions: show, new, create, edit, update, destroy
      # (no changes needed, just ensure coordinator is included in permitted params)

      private

      def set_academic_program
        @academic_program = AcademicProgram.includes(:coordinator).find(params[:id])
      end

      def load_coordinators
        @coordinators = User.coordinators
                           .order(Arel.sql("COALESCE(NULLIF(first_name, ''), email) ASC"))
                           .select(:id, :first_name, :last_name, :email)
      end

      def academic_program_params
        permitted = params.require(:academic_program).permit(
          :name, :code, :description, :active, :organization_id,
          :graduation_profile, :coordinator_id,  # <- New param
          specific_competencies: [],
          performance_scopes: [],
          employability_competencies: [:title, :description]
        )

        # Clean up empty values from arrays
        permitted[:specific_competencies] = permitted[:specific_competencies]&.reject(&:blank?) || []
        permitted[:performance_scopes] = permitted[:performance_scopes]&.reject(&:blank?) || []
        permitted[:employability_competencies] = permitted[:employability_competencies]&.reject { |c| c[:title].blank? && c[:description].blank? } || []

        permitted
      end
    end
  end
end
```

**Rationale:**
- Eager loading de coordinator para evitar N+1 queries
- load_coordinators before_action para reutilizar en new/edit/create/update
- Ordenamiento alfabético de coordinadores por nombre o email
- Inclusión de coordinator_id en strong parameters

### 4. View: Form Partial

**Ubicación:** `app/views/admin/curriculum_management/academic_programs/_form.html.erb`

**Cambios:** Agregar después del campo de organización:

```erb
<%# Coordinator Assignment %>
<div>
  <%= f.label :coordinator_id, "Coordinador Académico", class: "block text-sm font-medium text-slate-900 mb-2" %>
  <%= f.select :coordinator_id,
      options_from_collection_for_select(
        @coordinators,
        :id,
        ->(c) { "#{c.full_name || c.display_name} (#{c.email})" },
        academic_program.coordinator_id
      ),
      {
        prompt: "Sin coordinador asignado",
        include_blank: true
      },
      class: input_classes(state: academic_program.errors[:coordinator_id].any? ? :error : :default, size: :md) %>
  <% if academic_program.errors[:coordinator_id].any? %>
    <p class="mt-1 text-sm text-red-600">
      <%= academic_program.errors[:coordinator_id].first %>
    </p>
  <% end %>
  <p class="mt-1 text-sm text-slate-500">
    Un coordinador solo puede estar asignado a un programa a la vez
  </p>
</div>
```

**Rationale:**
- Select con opción blank para permitir remover asignación
- Formato "Nombre (email)" para identificación clara
- Mensaje de error contextual con nombre del programa conflictivo
- Hint text explicando la restricción de unicidad
- Uso de design system helpers (input_classes)

### 5. View: Show Page

**Ubicación:** `app/views/admin/curriculum_management/academic_programs/show.html.erb`

**Cambios:** Agregar nueva card después de "Info Card":

```erb
<%# Coordinator Card %>
<div class="bg-white rounded-xl border border-slate-200 p-6 shadow-sm">
  <h2 class="font-serif text-lg font-semibold text-slate-900 mb-4">Coordinador Académico</h2>
  <% if @academic_program.has_coordinator? %>
    <div class="space-y-3">
      <div>
        <dt class="text-sm text-slate-500">Nombre</dt>
        <dd class="text-slate-900 mt-1 font-medium"><%= @academic_program.coordinator_name %></dd>
      </div>
      <div>
        <dt class="text-sm text-slate-500">Email</dt>
        <dd class="text-slate-900 mt-1">
          <a href="mailto:<%= @academic_program.coordinator_email %>"
             class="text-slate-600 hover:text-slate-900 underline">
            <%= @academic_program.coordinator_email %>
          </a>
        </dd>
      </div>
      <div class="pt-3 border-t border-slate-200">
        <%= link_to edit_admin_curriculum_management_academic_program_path(@academic_program),
            class: "text-sm text-slate-600 hover:text-slate-900 inline-flex items-center" do %>
          <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z"></path>
          </svg>
          Cambiar coordinador
        <% end %>
      </div>
    </div>
  <% else %>
    <div class="text-center py-4">
      <svg class="mx-auto h-10 w-10 text-slate-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"></path>
      </svg>
      <p class="text-slate-500 text-sm mt-2">No hay coordinador asignado</p>
      <%= link_to "Asignar coordinador",
          edit_admin_curriculum_management_academic_program_path(@academic_program),
          class: "text-sm text-slate-600 hover:text-slate-900 mt-2 inline-block" %>
    </div>
  <% end %>
</div>
```

**Rationale:**
- Card dedicada para información del coordinador
- Estado vacío con CTA para asignar
- Link a email para contacto directo
- Consistencia visual con otras cards del sistema

### 6. View: Index Page

**Ubicación:** `app/views/admin/curriculum_management/academic_programs/index.html.erb`

**Cambios:** Modificar el loop de programas para incluir coordinador:

```erb
<% programs.each do |program| %>
  <div class="px-6 py-4 flex items-center justify-between hover:bg-slate-50">
    <div class="flex-1 grid grid-cols-1 md:grid-cols-3 gap-4">
      <div>
        <div class="flex items-center gap-2">
          <h3 class="font-medium text-slate-900"><%= program.name %></h3>
          <span class="<%= program.active ? 'bg-green-100 text-green-800' : 'bg-slate-100 text-slate-600' %> px-2 py-0.5 rounded text-xs font-medium">
            <%= program.active ? 'Activo' : 'Inactivo' %>
          </span>
        </div>
        <p class="text-sm text-slate-500">Código: <%= program.code %></p>
      </div>
      <div>
        <p class="text-sm text-slate-500">Coordinador</p>
        <p class="text-sm text-slate-900 mt-0.5">
          <%= program.has_coordinator? ? program.coordinator_name : "—" %>
        </p>
      </div>
      <div>
        <p class="text-sm text-slate-500">Planes de estudio</p>
        <p class="text-sm text-slate-900 mt-0.5">
          <%= pluralize(program.curriculum_plans.count, 'plan') %>
        </p>
      </div>
    </div>
    <div class="flex items-center gap-3 ml-4">
      <%= link_to "Ver", admin_curriculum_management_academic_program_path(program), class: "text-sm text-slate-600 hover:text-slate-900" %>
      <%= link_to "Editar", edit_admin_curriculum_management_academic_program_path(program), class: "text-sm text-slate-600 hover:text-slate-900" %>
    </div>
  </div>
<% end %>
```

**Rationale:**
- Grid layout para organizar información en columnas
- Columna dedicada para coordinador
- Dash (—) como indicador visual de "sin coordinador"
- Responsive design con grid-cols-1 md:grid-cols-3

## Data Models

### AcademicProgram

```ruby
# Table: academic_programs
# Columns:
#   id: bigint (PK)
#   name: string
#   code: string (unique)
#   description: text
#   active: boolean (default: true)
#   graduation_profile: text
#   specific_competencies: jsonb (default: [])
#   employability_competencies: jsonb (default: [])
#   performance_scopes: jsonb (default: [])
#   organization_id: bigint (FK)
#   coordinator_id: bigint (FK, nullable, unique where not null) <- NEW
#   created_at: datetime
#   updated_at: datetime
```

### User (relevant fields)

```ruby
# Table: users
# Columns:
#   id: bigint (PK)
#   email: string (unique)
#   first_name: string
#   last_name: string
#   admin: boolean (default: false)
#   role: integer (enum: profesor=0, coordinator=1, default: profesor)
#   ...
```

## Error Handling

### Validation Errors

**Escenario 1:** Coordinador ya asignado a otro programa
```ruby
# Error message format:
"Coordinator ya está asignado al programa 'Desarrollo de Software'"

# Handling:
- Display error in form below select field
- Use red text (text-red-600) for visibility
- Maintain form state (don't clear selection)
```

**Escenario 2:** Usuario seleccionado no tiene rol coordinator
```ruby
# Error message:
"Coordinator debe ser un usuario con rol de coordinador"

# Handling:
- Should not occur in normal flow (select only shows coordinators)
- Defensive validation in case of direct API calls or data manipulation
```

**Escenario 3:** Coordinador eliminado del sistema
```ruby
# Handling:
- Foreign key with on_delete: :nullify
- Program coordinator_id set to null automatically
- No error, graceful degradation
```

### Success Messages

```ruby
# On successful assignment:
flash[:success] = "Programa académico actualizado exitosamente."

# On successful removal:
flash[:success] = "Programa académico actualizado exitosamente."
```

## Testing Strategy

### Model Tests

**Ubicación:** `spec/models/academic_program_spec.rb`

```ruby
RSpec.describe AcademicProgram, type: :model do
  describe "associations" do
    it { should belong_to(:coordinator).class_name("User").optional }
  end

  describe "validations" do
    context "coordinator uniqueness" do
      let(:coordinator) { create(:user, role: :coordinator) }
      let!(:program1) { create(:academic_program, coordinator: coordinator) }

      it "prevents assigning same coordinator to multiple programs" do
        program2 = build(:academic_program, coordinator: coordinator)
        expect(program2).not_to be_valid
        expect(program2.errors[:coordinator_id]).to include(match(/ya está asignado/))
      end

      it "allows updating program with same coordinator" do
        program1.name = "Updated Name"
        expect(program1).to be_valid
      end

      it "allows nil coordinator" do
        program = build(:academic_program, coordinator: nil)
        expect(program).to be_valid
      end
    end

    context "coordinator role validation" do
      it "rejects users without coordinator role" do
        profesor = create(:user, role: :profesor)
        program = build(:academic_program, coordinator: profesor)
        expect(program).not_to be_valid
        expect(program.errors[:coordinator_id]).to include(match(/rol de coordinador/))
      end
    end
  end

  describe "scopes" do
    let!(:with_coord) { create(:academic_program, coordinator: create(:user, role: :coordinator)) }
    let!(:without_coord) { create(:academic_program, coordinator: nil) }

    it "filters programs with coordinator" do
      expect(AcademicProgram.with_coordinator).to include(with_coord)
      expect(AcademicProgram.with_coordinator).not_to include(without_coord)
    end

    it "filters programs without coordinator" do
      expect(AcademicProgram.without_coordinator).to include(without_coord)
      expect(AcademicProgram.without_coordinator).not_to include(with_coord)
    end
  end

  describe "#has_coordinator?" do
    it "returns true when coordinator assigned" do
      program = create(:academic_program, coordinator: create(:user, role: :coordinator))
      expect(program.has_coordinator?).to be true
    end

    it "returns false when no coordinator" do
      program = create(:academic_program, coordinator: nil)
      expect(program.has_coordinator?).to be false
    end
  end
end
```

### Controller Tests

**Ubicación:** `spec/requests/admin/curriculum_management/academic_programs_spec.rb`

```ruby
RSpec.describe "Admin::CurriculumManagement::AcademicPrograms", type: :request do
  let(:admin) { create(:user, admin: true) }
  let(:organization) { create(:organization) }
  let(:coordinator) { create(:user, role: :coordinator) }

  before { sign_in admin }

  describe "GET /admin/curriculum_management/academic_programs/:id" do
    it "displays coordinator information" do
      program = create(:academic_program, coordinator: coordinator)
      get admin_curriculum_management_academic_program_path(program)

      expect(response).to have_http_status(:success)
      expect(response.body).to include(coordinator.display_name)
      expect(response.body).to include(coordinator.email)
    end

    it "displays no coordinator message when not assigned" do
      program = create(:academic_program, coordinator: nil)
      get admin_curriculum_management_academic_program_path(program)

      expect(response).to have_http_status(:success)
      expect(response.body).to include("No hay coordinador asignado")
    end
  end

  describe "PATCH /admin/curriculum_management/academic_programs/:id" do
    let(:program) { create(:academic_program) }

    it "assigns coordinator successfully" do
      patch admin_curriculum_management_academic_program_path(program),
            params: { academic_program: { coordinator_id: coordinator.id } }

      expect(program.reload.coordinator).to eq(coordinator)
      expect(flash[:success]).to be_present
    end

    it "removes coordinator when blank" do
      program.update(coordinator: coordinator)

      patch admin_curriculum_management_academic_program_path(program),
            params: { academic_program: { coordinator_id: "" } }

      expect(program.reload.coordinator).to be_nil
    end

    it "rejects duplicate coordinator assignment" do
      other_program = create(:academic_program, coordinator: coordinator)

      patch admin_curriculum_management_academic_program_path(program),
            params: { academic_program: { coordinator_id: coordinator.id } }

      expect(response).to have_http_status(:unprocessable_entity)
      expect(response.body).to include("ya está asignado")
    end
  end
end
```

### Integration Tests (Optional)

**Ubicación:** `spec/system/admin/academic_program_coordinator_assignment_spec.rb`

```ruby
RSpec.describe "Academic Program Coordinator Assignment", type: :system do
  let(:admin) { create(:user, admin: true) }
  let(:coordinator) { create(:user, role: :coordinator, first_name: "Juan", last_name: "Pérez") }
  let(:program) { create(:academic_program) }

  before do
    sign_in admin
  end

  it "assigns coordinator to program" do
    visit edit_admin_curriculum_management_academic_program_path(program)

    select "Juan Pérez (#{coordinator.email})", from: "Coordinador Académico"
    click_button "Actualizar"

    expect(page).to have_content("Programa académico actualizado exitosamente")
    expect(page).to have_content("Juan Pérez")
  end

  it "shows error when coordinator already assigned" do
    other_program = create(:academic_program, coordinator: coordinator)

    visit edit_admin_curriculum_management_academic_program_path(program)

    select "Juan Pérez (#{coordinator.email})", from: "Coordinador Académico"
    click_button "Actualizar"

    expect(page).to have_content("ya está asignado al programa")
    expect(page).to have_content(other_program.name)
  end
end
```

## Dependencies

### Gems
No se requieren gems adicionales. La funcionalidad usa:
- Rails 8.1 (ActiveRecord, ActionView)
- Devise (ya instalado para autenticación)
- RSpec Rails (ya instalado para testing)
- FactoryBot (ya instalado para fixtures)

### Database
- PostgreSQL (ya configurado)
- Requiere migración para agregar columna coordinator_id

### Design System
- Aurora16 design system (ya implementado)
- Helpers: `input_classes`, `button_classes`
- Tailwind CSS classes

## Implementation Phases

### Phase 1: Database & Models (Core)
1. Crear migración para agregar coordinator_id
2. Actualizar modelo AcademicProgram con asociación y validaciones
3. Actualizar modelo User con asociación inversa
4. Ejecutar migración y verificar schema

### Phase 2: Controller & Strong Parameters
1. Actualizar controller para incluir coordinator_id en params
2. Agregar before_action para cargar coordinadores
3. Incluir eager loading de coordinator en queries

### Phase 3: Views - Form
1. Agregar campo select de coordinador en _form.html.erb
2. Implementar manejo de errores de validación
3. Agregar hint text explicativo

### Phase 4: Views - Show & Index
1. Agregar card de coordinador en show.html.erb
2. Agregar columna de coordinador en index.html.erb
3. Implementar estados vacíos

### Phase 5: Testing
1. Escribir model specs para validaciones y asociaciones
2. Escribir controller specs para CRUD operations
3. Escribir integration specs para flujo completo (opcional)

## Rationale for Key Decisions

### 1. Relación 1:1 (Un coordinador por programa)

**Decisión:** Implementar validación de unicidad en coordinator_id

**Razones:**
- Simplifica la gestión de responsabilidades
- Evita conflictos de autoridad
- Facilita la trazabilidad de decisiones
- Alineado con el intent original

**Alternativas consideradas:**
- Múltiples coordinadores por programa: Rechazada por complejidad y fuera de alcance
- Tabla intermedia program_coordinators: Rechazada por over-engineering para el caso de uso actual

### 2. Asignación Opcional

**Decisión:** coordinator_id es nullable

**Razones:**
- Programas pueden estar en fase de configuración
- Flexibilidad operativa para instituciones
- No bloquea la creación de programas
- Permite transición gradual

**Alternativas consideradas:**
- Coordinador obligatorio: Rechazada por rigidez operativa

### 3. Validación con Mensaje Contextual

**Decisión:** Mensaje de error incluye nombre del programa conflictivo

**Razones:**
- Mejora UX al proporcionar información accionable
- Reduce frustración del usuario
- Facilita resolución del conflicto
- Transparencia en las restricciones del sistema

**Implementación:**
```ruby
validates :coordinator_id, uniqueness: {
  message: ->(object, data) do
    existing_program = AcademicProgram.where(coordinator_id: object.coordinator_id)
                                      .where.not(id: object.id)
                                      .first
    "ya está asignado al programa '#{existing_program.name}'"
  end
}
```

### 4. Índice Único Parcial

**Decisión:** Usar índice único con condición WHERE coordinator_id IS NOT NULL

**Razones:**
- Permite múltiples programas sin coordinador (NULL values)
- Garantiza unicidad solo cuando hay asignación
- Performance: índice más pequeño
- Estándar de PostgreSQL para este patrón

**SQL:**
```sql
CREATE UNIQUE INDEX index_academic_programs_on_coordinator_id
ON academic_programs (coordinator_id)
WHERE coordinator_id IS NOT NULL;
```

### 5. Integración en Vistas Existentes

**Decisión:** Agregar campos en formularios y vistas existentes sin crear nuevas páginas

**Razones:**
- Mantiene flujo de trabajo existente
- Reduce curva de aprendizaje
- Consistencia con gestión de otros atributos
- Evita fragmentación de la UI

### 6. Eager Loading de Coordinator

**Decisión:** Incluir coordinator en includes() de queries

**Razones:**
- Previene N+1 queries
- Mejora performance en index y show
- Patrón estándar de Rails
- Costo mínimo cuando no hay coordinador (LEFT JOIN)

**Implementación:**
```ruby
@programs_by_organization = Organization.includes(academic_programs: :coordinator)
```

### 7. Dependent: Nullify

**Decisión:** Usar dependent: :nullify en asociación User -> AcademicProgram

**Razones:**
- Preserva integridad de datos históricos
- Evita eliminación en cascada no deseada
- Permite auditoría de cambios
- Graceful degradation cuando coordinador es eliminado

**Alternativa considerada:**
- dependent: :restrict_with_error: Rechazada porque bloquearía eliminación de usuarios

### 8. Scopes para Queries Comunes

**Decisión:** Implementar scopes with_coordinator, without_coordinator, coordinators_with_program, coordinators_without_program

**Razones:**
- Facilita reportes y analytics futuros
- Encapsula lógica de negocio
- Reutilizable en diferentes contextos
- Mejora legibilidad del código

### 9. Design System Consistency

**Decisión:** Usar helpers del design system (input_classes, button_classes) y componentes existentes

**Razones:**
- Consistencia visual con resto de la aplicación
- Mantenibilidad (cambios centralizados)
- Accesibilidad garantizada
- Reduce código duplicado

### 10. Testing Strategy

**Decisión:** Priorizar model y controller tests, integration tests opcionales

**Razones:**
- Model tests validan lógica de negocio crítica
- Controller tests validan flujo de datos
- Integration tests son costosos y pueden ser opcionales para MVP
- Balance entre cobertura y velocidad de desarrollo
