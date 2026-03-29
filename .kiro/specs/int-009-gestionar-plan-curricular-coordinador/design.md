# Design Document

## Overview

Esta funcionalidad extiende el namespace de coordinator para incluir la gestión completa de curriculum_plans (planes curriculares). El diseño reutiliza la lógica y estructura visual existente en el namespace admin, adaptándola para el contexto del coordinador académico que gestiona un único programa.

**Decisiones clave:**
- Reutilizar la estructura de controladores y vistas de admin como base
- Mantener la misma validación y lógica de negocio
- Adaptar la navegación para el contexto de coordinador (un solo programa)
- Simplificar breadcrumbs y navegación al eliminar la selección de organización/programa

## Architecture

### Component Diagram

```
Coordinator::DashboardController
         |
         v
Coordinator::CurriculumPlansController
         |
         +-- index (embedded in dashboard)
         +-- show
         +-- new
         +-- create
         +-- edit
         +-- update
         |
         v
    CurriculumPlan Model
         |
         v
    Views (coordinator/curriculum_plans/)
```

### Route Structure

```ruby
namespace :coordinator do
  root to: "dashboard#index"

  resource :academic_program, only: [:edit, :update]

  # New routes for curriculum plans
  resources :curriculum_plans, except: [:index, :destroy] do
    # Future: modular certifications and didactic units
  end
end
```

**Rationale:**
- No incluimos `index` porque el listado se muestra en el dashboard
- No incluimos `destroy` por seguridad (solo admin puede eliminar)
- Mantenemos show, new, create, edit, update para gestión completa

## Components and Interfaces

### 1. Coordinator::CurriculumPlansController

**Responsabilidades:**
- Gestionar CRUD de curriculum_plans para el programa del coordinador
- Validar ownership del programa académico
- Reutilizar lógica de validación de admin

**Métodos públicos:**
```ruby
# GET /coordinator/curriculum_plans/:id
def show
  # Muestra detalle del plan curricular
  # Incluye estadísticas de módulos y unidades
end

# GET /coordinator/curriculum_plans/new
def new
  # Formulario de creación
  # Pre-asigna academic_program_id del coordinador
end

# POST /coordinator/curriculum_plans
def create
  # Crea nuevo plan curricular
  # Valida ownership del programa
end

# GET /coordinator/curriculum_plans/:id/edit
def edit
  # Formulario de edición
end

# PATCH /coordinator/curriculum_plans/:id
def update
  # Actualiza plan curricular
  # Valida ownership del programa
end
```

**Before actions:**
```ruby
before_action :set_academic_program
before_action :validate_coordinator_ownership
before_action :set_curriculum_plan, only: [:show, :edit, :update]
before_action :validate_curriculum_plan_ownership, only: [:show, :edit, :update]
```

### 2. Coordinator::DashboardController (modificación)

**Cambios necesarios:**
- Cargar `@curriculum_plans` para el programa del coordinador
- Pasar datos a la vista para renderizar el listado

**Código adicional:**
```ruby
def index
  if current_user.has_coordinated_program?
    @academic_program = current_user.coordinated_program
    @curriculum_plans = @academic_program.curriculum_plans
                                         .order(active: :desc, name: :asc)
  end
end
```

### 3. Views Structure

```
app/views/coordinator/curriculum_plans/
├── show.html.erb          # Detalle del plan
├── new.html.erb           # Formulario de creación
├── edit.html.erb          # Formulario de edición
├── _form.html.erb         # Formulario compartido
└── _curriculum_plan_card.html.erb  # Card para listado (partial)
```

**Modificación en dashboard:**
```
app/views/coordinator/dashboard/
└── index.html.erb         # Incluir listado de curriculum_plans
```

## Data Models

No se requieren cambios en los modelos existentes. Se utilizan:

**CurriculumPlan:**
- `academic_program_id` (foreign key)
- `name`, `duration_years`, `total_credits`
- `active_from`, `active_until`
- `active` (boolean)
- `approved_by`, `approval_date`

**AcademicProgram:**
- `coordinator_id` (foreign key a User)
- Relación: `has_many :curriculum_plans`

**User:**
- Método: `coordinated_program` (returns AcademicProgram)
- Método: `has_coordinated_program?` (returns boolean)

## Error Handling

### Validaciones de Ownership

```ruby
# En el controller
def validate_coordinator_ownership
  unless @academic_program&.coordinator_id == current_user.id
    flash[:alert] = "No tienes permisos para gestionar este programa."
    redirect_to coordinator_root_path
  end
end

def validate_curriculum_plan_ownership
  unless @curriculum_plan.academic_program_id == @academic_program.id
    flash[:alert] = "No tienes permisos para acceder a este plan curricular."
    redirect_to coordinator_root_path
  end
end
```

### Validaciones de Modelo

Reutilizar las validaciones existentes en CurriculumPlan:
- `active_until` debe ser posterior a `active_from`
- Campos requeridos: name, duration_years, total_credits, active_from, active_until
- Numericality: duration_years > 0, total_credits > 0

### Mensajes de Error

```ruby
# Creación exitosa
flash[:success] = "Plan de estudios creado exitosamente."

# Actualización exitosa
flash[:success] = "Plan de estudios actualizado exitosamente."

# Error de validación
flash.now[:error] = "No se pudo guardar el plan de estudios."

# Error de permisos
flash[:alert] = "No tienes permisos para realizar esta acción."
```

## Testing Strategy

### Request Specs

Crear specs en `spec/requests/coordinator/curriculum_plans_spec.rb`:

**Escenarios a cubrir:**
1. Coordinador puede ver detalle de curriculum_plan de su programa
2. Coordinador puede crear curriculum_plan para su programa
3. Coordinador puede editar curriculum_plan de su programa
4. Coordinador NO puede acceder a curriculum_plan de otro programa
5. Usuario sin programa asignado es redirigido
6. Usuario no-coordinador no puede acceder

### Controller Specs (opcional)

Si se requiere mayor cobertura, crear specs en `spec/controllers/coordinator/curriculum_plans_controller_spec.rb`.

### Model Specs

No se requieren nuevos specs de modelo, ya que CurriculumPlan ya tiene cobertura.

## UI/UX Design

### Dashboard - Listado de Curriculum Plans

**Ubicación:** Debajo de la descripción del programa en `/coordinator`

**Estructura visual:**
```
┌─────────────────────────────────────────────────┐
│ Planes de Estudio                    [+ Nuevo]  │
├─────────────────────────────────────────────────┤
│ Plan 2024-2026                    [Activo]      │
│ 3 años · 120 créditos · 01/2024 - 12/2026  →   │
├─────────────────────────────────────────────────┤
│ Plan 2022-2024                    [No Activo]   │
│ 3 años · 110 créditos · 01/2022 - 12/2024  →   │
└─────────────────────────────────────────────────┘
```

**Empty state:**
```
┌─────────────────────────────────────────────────┐
│ Planes de Estudio                               │
├─────────────────────────────────────────────────┤
│                                                 │
│              📋                                 │
│   No hay planes de estudio asociados            │
│                                                 │
│         [Crear primer plan]                     │
│                                                 │
└─────────────────────────────────────────────────┘
```

### Show View - Detalle del Plan

**Estructura:**
- Breadcrumb: Dashboard → Nombre del plan
- Header: Nombre del plan + badge de estado + botones (Editar)
- Card de información: Datos del plan
- Card de estadísticas: Módulos y unidades
- Card de aprobación: Información de aprobación (si existe)
- Sección de módulos (placeholder para futura implementación)

### Form Views - New/Edit

**Campos del formulario:**
1. Nombre del plan (text_field)
2. Duración en años (number_field)
3. Total de créditos (number_field)
4. Fecha de inicio de vigencia (date_field)
5. Fecha de fin de vigencia (date_field)
6. Estado activo (checkbox)
7. Aprobado por (text_field, opcional)
8. Fecha de aprobación (date_field, opcional)

**Validaciones en cliente:**
- Fecha fin > Fecha inicio
- Números positivos para duración y créditos

## Dependencies

**Gems existentes:**
- Rails 8.1
- Turbo Rails (para navegación SPA)
- Stimulus (para interacciones)

**No se requieren nuevas dependencias.**

## Implementation Phases

### Fase 1: Routing y Controller Base
1. Agregar rutas en `config/routes.rb`
2. Crear `Coordinator::CurriculumPlansController`
3. Implementar before_actions de validación

### Fase 2: Vistas de Gestión
1. Crear vista `show.html.erb`
2. Crear vista `new.html.erb`
3. Crear vista `edit.html.erb`
4. Crear partial `_form.html.erb`

### Fase 3: Integración con Dashboard
1. Modificar `Coordinator::DashboardController#index`
2. Crear partial `_curriculum_plan_card.html.erb`
3. Integrar listado en `dashboard/index.html.erb`
4. Implementar empty state

### Fase 4: Testing
1. Crear request specs
2. Validar permisos y ownership
3. Validar flujos completos (CRUD)

## Rationale for Key Decisions

### 1. No incluir acción de eliminación (destroy)

**Decisión:** Solo admin puede eliminar curriculum_plans.

**Razón:**
- Los planes curriculares son datos críticos con dependencias (módulos, unidades)
- La eliminación accidental podría afectar la integridad de datos
- El coordinador puede desactivar un plan (active: false) sin eliminarlo

### 2. Reutilizar lógica de admin sin herencia

**Decisión:** Duplicar código del controller de admin en lugar de usar herencia.

**Razón:**
- Mantiene separación clara de responsabilidades
- Evita acoplamiento entre namespaces
- Facilita futuras modificaciones específicas de coordinador
- Sigue el patrón existente en el proyecto (Admin::BaseController vs Coordinator::BaseController)

### 3. Listado embebido en dashboard en lugar de ruta index separada

**Decisión:** Mostrar curriculum_plans en el dashboard principal.

**Razón:**
- El coordinador gestiona un solo programa, no necesita vista de índice general
- Mejora UX al tener toda la información en una sola vista
- Reduce clics de navegación
- Consistente con el diseño actual del dashboard de coordinador

### 4. Validación de ownership en múltiples niveles

**Decisión:** Validar ownership tanto del programa como del curriculum_plan.

**Razón:**
- Seguridad en profundidad (defense in depth)
- Previene acceso mediante manipulación de URLs
- Protege contra errores de lógica en el código
- Cumple con mejores prácticas de seguridad Rails

### 5. Mantener mismos campos y validaciones que admin

**Decisión:** No simplificar ni modificar campos del formulario.

**Razón:**
- Consistencia de datos entre admin y coordinator
- Evita discrepancias en la información
- El coordinador necesita acceso completo a los datos académicos
- Facilita futuras migraciones o cambios de rol
