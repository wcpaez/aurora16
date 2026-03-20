# Design Document

## Overview

Esta funcionalidad agrega la capacidad de edición de programas académicos en el namespace coordinador. La implementación replica la UI y comportamiento funcional de la pantalla de admin, pero oculta los campos que no corresponden al rol de coordinador (organización, coordinador académico, y programa activo).

**Decisiones clave:**
- Crear un controlador separado en el namespace Coordinator para manejar la edición
- Replicar la estructura visual de admin pero en vistas propias del namespace coordinador
- Reutilizar los mismos Stimulus controllers (array-field, employability-field) ya existentes
- Validar que el coordinador solo pueda editar su programa asignado
- Permitir actualizar solo los campos accesibles al coordinador

## Architecture

### Component Structure

```
Coordinator Namespace
├── AcademicProgramsController
│   ├── edit action (GET)
│   └── update action (PATCH)
├── Views
│   ├── edit.html.erb (estructura similar a admin)
│   └── _form.html.erb (formulario sin campos restringidos)
└── Routes
    ├── GET /coordinator/academic_program/edit
    └── PATCH /coordinator/academic_program
```

### Data Flow

```
1. Coordinador accede a /coordinator/academic_program/edit
2. BaseController valida rol de coordinador
3. AcademicProgramsController#edit:
   - Obtiene current_user.coordinated_program
   - Valida que existe programa asignado
   - Renderiza vista de edición
4. Coordinador modifica campos y envía formulario
5. AcademicProgramsController#update:
   - Valida ownership del programa
   - Filtra params permitidos (sin organization_id, coordinator_id, active)
   - Actualiza programa académico
   - Redirige con mensaje de éxito/error
```

### Authorization Flow

```
┌─────────────────────────────────────────┐
│ Coordinator accesses edit route         │
└──────────────┬──────────────────────────┘
               │
               ▼
┌─────────────────────────────────────────┐
│ BaseController validates coordinator    │
│ role (already implemented)              │
└──────────────┬──────────────────────────┘
               │
               ▼
┌─────────────────────────────────────────┐
│ Controller checks coordinated_program   │
│ exists and belongs to current_user      │
└──────────────┬──────────────────────────┘
               │
               ▼
┌─────────────────────────────────────────┐
│ Render edit form or redirect with error│
└─────────────────────────────────────────┘
```

## Components and Interfaces

### Controller: Coordinator::AcademicProgramsController

**Location:** `app/controllers/coordinator/academic_programs_controller.rb`

**Actions:**
- `edit`: Renderiza formulario de edición
- `update`: Procesa actualización del programa

**Authorization:**
- Hereda de `Coordinator::BaseController` (valida rol coordinador)
- Valida que `current_user.coordinated_program` existe
- Valida que el programa a editar pertenece al coordinador

**Key Methods:**

```ruby
class Coordinator::AcademicProgramsController < BaseController
  before_action :set_academic_program
  before_action :validate_coordinator_ownership

  def edit
    # Renderiza formulario de edición
  end

  def update
    if @academic_program.update(academic_program_params)
      # Success: redirect con mensaje
    else
      # Error: re-render con errores
    end
  end

  private

  def set_academic_program
    @academic_program = current_user.coordinated_program
    redirect_to coordinator_root_path, alert: "..." unless @academic_program
  end

  def validate_coordinator_ownership
    # Validación adicional si es necesario
  end

  def academic_program_params
    # Permitir solo campos editables por coordinador
    # NO incluir: organization_id, coordinator_id, active
  end
end
```

### Views

**Location:** `app/views/coordinator/academic_programs/`

**Files:**
- `edit.html.erb`: Vista principal de edición
- `_form.html.erb`: Formulario de edición (sin campos restringidos)

**Structure of edit.html.erb:**
```erb
<%# Similar structure to admin edit view %>
<% content_for :title, "Editar #{@academic_program.name}" %>
<% content_for :page_title, "Editar Programa" %>

<div class="max-w-3xl">
  <%# Breadcrumb (simplified for coordinator) %>
  <nav class="flex items-center gap-2 text-sm text-slate-600 mb-6">
    <%= link_to "Dashboard", coordinator_root_path %>
    <svg>...</svg>
    <span>Editar Programa</span>
  </nav>

  <div class="bg-white rounded-xl border border-slate-200 p-8 shadow-sm">
    <h1>Editar Programa Académico</h1>
    <p>Actualiza la información de <%= @academic_program.name %></p>
    <%= render "form", academic_program: @academic_program %>
  </div>
</div>
```

**Structure of _form.html.erb:**
```erb
<%# Replica admin form structure %>
<%= form_with(model: academic_program,
              url: coordinator_academic_program_path,
              method: :patch,
              local: true,
              class: "space-y-6") do |f| %>

  <%# Error messages %>
  <% if academic_program.errors.any? %>
    ...
  <% end %>

  <%# EXCLUDED: organization_id field %>
  <%# EXCLUDED: coordinator_id field %>

  <%# Name field %>
  <div>
    <%= f.label :name, ... %>
    <%= f.text_field :name, ... %>
  </div>

  <%# Code field %>
  <div>
    <%= f.label :code, ... %>
    <%= f.text_field :code, ... %>
  </div>

  <%# Description field %>
  <div>
    <%= f.label :description, ... %>
    <%= f.text_area :description, ... %>
  </div>

  <%# EXCLUDED: active checkbox %>

  <%# Graduation Profile %>
  <div>
    <%= f.label :graduation_profile, ... %>
    <%= f.text_area :graduation_profile, ... %>
  </div>

  <%# Specific Competencies (with array-field controller) %>
  <div data-controller="array-field">
    ...
  </div>

  <%# Employability Competencies (with employability-field controller) %>
  <div data-controller="employability-field">
    ...
  </div>

  <%# Performance Scopes (with array-field controller) %>
  <div data-controller="array-field">
    ...
  </div>

  <%# Submit buttons %>
  <div class="flex items-center justify-end gap-3 pt-6 border-t border-slate-200">
    <%= link_to "Cancelar", coordinator_root_path, ... %>
    <%= f.submit "Actualizar", ... %>
  </div>
<% end %>
```

### Routes

**Location:** `config/routes.rb`

**New Routes:**
```ruby
namespace :coordinator do
  root to: "dashboard#index"

  # Singular resource for academic program (coordinator has only one)
  resource :academic_program, only: [:edit, :update]
end
```

**Rationale for singular resource:**
- Un coordinador solo tiene un programa académico asignado
- No necesita index, show, new, create, destroy
- Solo necesita edit y update
- URL más limpia: `/coordinator/academic_program/edit` vs `/coordinator/academic_programs/:id/edit`

## Data Models

No se requieren cambios en los modelos. La estructura actual ya soporta la funcionalidad:

```ruby
# User model (existente)
has_one :coordinated_program,
        class_name: "AcademicProgram",
        foreign_key: :coordinator_id,
        dependent: :nullify

# AcademicProgram model (existente)
belongs_to :coordinator,
           class_name: "User",
           optional: true
```

## Error Handling

### Authorization Errors

**Coordinador sin programa asignado:**
- Redirect a `coordinator_root_path`
- Flash alert: "No tienes un programa académico asignado"

**Coordinador intenta editar programa que no le pertenece:**
- No debería ocurrir con singular resource
- Si ocurre: redirect con error

### Validation Errors

**Campos requeridos vacíos:**
- Re-render formulario con errores
- Mostrar mensajes de error en campos específicos
- Flash error: "No se pudo actualizar el programa académico"

**Código duplicado:**
- Validación de uniqueness en modelo
- Mostrar error en campo code

### Edge Cases

**Programa eliminado durante edición:**
- Validación en `set_academic_program`
- Redirect con mensaje apropiado

**Coordinador desasignado durante edición:**
- Validación en `validate_coordinator_ownership`
- Redirect con mensaje apropiado

## Testing Strategy

### Request Specs

**Location:** `spec/requests/coordinator/academic_programs_spec.rb`

**Test Cases:**

1. **GET /coordinator/academic_program/edit**
   - Coordinador con programa asignado: renderiza formulario
   - Coordinador sin programa asignado: redirect con error
   - Usuario no coordinador: redirect (handled by BaseController)

2. **PATCH /coordinator/academic_program**
   - Con datos válidos: actualiza y redirect con éxito
   - Con datos inválidos: re-render con errores
   - Intento de actualizar campos restringidos: ignora esos campos
   - Coordinador sin programa: redirect con error

### Manual Testing Checklist

- [ ] Acceder a edit como coordinador con programa asignado
- [ ] Verificar que campos restringidos no se muestran
- [ ] Agregar/eliminar competencias específicas
- [ ] Agregar/eliminar competencias de empleabilidad
- [ ] Agregar/eliminar ámbitos de desempeño
- [ ] Guardar con datos válidos
- [ ] Guardar con datos inválidos (campos requeridos vacíos)
- [ ] Verificar que organization_id, coordinator_id, active no se actualizan
- [ ] Acceder como coordinador sin programa asignado
- [ ] Comparar UI con admin edit view

## UI/UX Design

### Visual Parity with Admin

**Elementos a mantener:**
- Mismo layout de formulario (max-w-3xl)
- Mismos estilos de inputs (input_classes helper)
- Mismos estilos de botones (button_classes helper)
- Misma estructura de secciones
- Mismos Stimulus controllers para campos dinámicos
- Mismos placeholders y textos de ayuda

**Elementos a modificar:**
- Breadcrumb simplificado (sin organización)
- Título adaptado al contexto de coordinador
- Botón cancelar redirige a coordinator_root_path

### Field Layout

```
┌─────────────────────────────────────────┐
│ Nombre del Programa          [input]   │
│ Código del Programa          [input]   │
│ Descripción                  [textarea]│
│ Perfil de Egreso             [textarea]│
│                                         │
│ Competencias Específicas               │
│ [input] [X]                            │
│ [input] [X]                            │
│ [+ Agregar competencia]                │
│                                         │
│ Competencias para la Empleabilidad     │
│ ┌─────────────────────────────────┐   │
│ │ Título    [input]          [X]  │   │
│ │ Descripción [textarea]          │   │
│ └─────────────────────────────────┘   │
│ [+ Agregar competencia de empleab.]   │
│                                         │
│ Ámbitos de Desempeño                   │
│ [input] [X]                            │
│ [input] [X]                            │
│ [+ Agregar ámbito]                     │
│                                         │
│ [Cancelar] [Actualizar]                │
└─────────────────────────────────────────┘
```

### Responsive Behavior

- Desktop: max-w-3xl container
- Mobile: Full width con padding reducido
- Inputs: Full width en todos los breakpoints
- Botones: Stack en mobile, inline en desktop

## Dependencies

### Existing Dependencies (no changes needed)

- Rails 8.1
- Tailwind CSS 4.3
- Stimulus controllers: array-field, employability-field
- Design System Aurora16 helpers

### Stimulus Controllers

**array-field controller** (existente):
- Usado para Competencias Específicas
- Usado para Ámbitos de Desempeño
- Funciona igual en namespace coordinador

**employability-field controller** (existente):
- Usado para Competencias de Empleabilidad
- Funciona igual en namespace coordinador

## Implementation Phases

### Phase 1: Controller y Routes
1. Crear `Coordinator::AcademicProgramsController`
2. Implementar actions `edit` y `update`
3. Agregar routes en namespace coordinator
4. Implementar validaciones de ownership

### Phase 2: Views
1. Crear `edit.html.erb` con estructura similar a admin
2. Crear `_form.html.erb` sin campos restringidos
3. Aplicar design system helpers
4. Configurar Stimulus controllers

### Phase 3: Testing
1. Crear request specs
2. Ejecutar manual testing checklist
3. Verificar paridad visual con admin

### Phase 4: Integration
1. Agregar link de edición en dashboard de coordinador
2. Verificar flujo completo end-to-end
3. Validar mensajes de éxito/error

## Rationale for Key Decisions

### Decisión 1: Singular resource en routes

**Razón:** Un coordinador solo tiene un programa académico asignado. Usar singular resource (`resource :academic_program`) en lugar de plural (`resources :academic_programs`) simplifica las URLs y refleja mejor la relación 1:1. No necesitamos ID en la URL porque siempre es `current_user.coordinated_program`.

### Decisión 2: Vistas separadas (no compartir partial con admin)

**Razón:** Aunque hay duplicación de código, mantener vistas separadas para admin y coordinator:
- Evita complejidad de condicionales en partials compartidos
- Permite evolución independiente de cada namespace
- Facilita mantenimiento (cambios en admin no afectan coordinator)
- Mejora claridad del código (cada namespace tiene sus propias vistas)

### Decisión 3: Reutilizar Stimulus controllers existentes

**Razón:** Los controllers array-field y employability-field son genéricos y funcionan en cualquier contexto. No hay necesidad de duplicarlos. Esto mantiene DRY en la capa de JavaScript.

### Decisión 4: Filtrar params en controller (no en modelo)

**Razón:** La restricción de campos editables es específica del rol coordinador, no del modelo AcademicProgram. El modelo debe permitir actualizar todos los campos (admin puede hacerlo). La restricción se implementa en `academic_program_params` del controller de coordinador.

### Decisión 5: Validar ownership en before_action

**Razón:** La validación de que el coordinador tiene un programa asignado debe ocurrir antes de cualquier acción. Usar `before_action :set_academic_program` asegura que todas las acciones tienen acceso a `@academic_program` y que el coordinador tiene permiso.

### Decisión 6: Redirect a coordinator_root_path en errores

**Razón:** El dashboard del coordinador es su punto de entrada principal. En caso de error (sin programa asignado, validación fallida, etc.), redirigir al dashboard proporciona un punto de partida familiar para el usuario.

## Security Considerations

### Authorization

- `Coordinator::BaseController` valida rol de coordinador (ya implementado)
- `set_academic_program` valida que existe programa asignado
- `validate_coordinator_ownership` valida que el programa pertenece al coordinador
- No se exponen endpoints para editar programas de otros coordinadores

### Parameter Filtering

- `academic_program_params` filtra campos permitidos
- NO permite actualizar: `organization_id`, `coordinator_id`, `active`
- Previene privilege escalation (coordinador no puede cambiar su organización o hacerse admin del programa)

### CSRF Protection

- Rails CSRF protection habilitado por defecto
- Form helpers generan tokens CSRF automáticamente

## Performance Considerations

### Database Queries

- `current_user.coordinated_program`: 1 query (relación has_one)
- No hay N+1 queries en el formulario
- No se requiere eager loading adicional

### Caching

- No se requiere caching específico para esta funcionalidad
- El formulario se renderiza bajo demanda (no es una página de alto tráfico)

### Asset Loading

- Stimulus controllers ya están cargados en el bundle principal
- No se requieren assets adicionales

## Accessibility Considerations

### Form Accessibility

- Labels asociados correctamente con inputs
- Mensajes de error vinculados a campos (aria-describedby)
- Botones con texto descriptivo
- Navegación por teclado funcional (Stimulus controllers compatibles)

### Visual Feedback

- Errores de validación claramente visibles
- Estados de éxito/error comunicados con flash messages
- Contraste de colores cumple WCAG (design system Aurora16)

## Future Enhancements (Out of Scope)

- Historial de cambios en programa académico
- Notificaciones a admin cuando coordinador edita programa
- Preview de cambios antes de guardar
- Validación de cambios que requieren aprobación de admin
- Exportación de información del programa en PDF
