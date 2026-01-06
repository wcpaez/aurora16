# Sistema de Entrega por Periodo (Term Delivery) - Documento de Diseño

## Resumen

El dominio Term Delivery gestiona el dictado operativo de cursos por periodo académico. Permite a administradores crear periodos académicos y ofertar cursos basados en el currículo canónico definido en Curriculum Management.

Este dominio implementa la separación DDD entre:
- **Currículo Canónico** (Curriculum Management): Estructura académica permanente - QUÉ se puede enseñar
- **Operación por Periodo** (Term Delivery): Instancias operativas temporales - CUÁNDO y CÓMO se dicta

## Arquitectura

### Context Map (DDD)

```
┌─────────────────────────────────────────────────────────────────────────┐
│                           Aurora16 System                                │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  ┌──────────────────────┐         ┌──────────────────────┐              │
│  │  Curriculum          │         │  Term Delivery       │              │
│  │  Management          │         │  (Este dominio)      │              │
│  │  ─────────────────   │         │  ─────────────────   │              │
│  │  Organization        │◄───────►│  AcademicPeriod      │              │
│  │  AcademicProgram     │ Shared  │  CourseOffering      │              │
│  │  CurriculumPlan      │ Kernel  │  TeachingAssignment  │              │
│  │  ModularCertification│         │                      │              │
│  │  DidacticUnit        │         │                      │              │
│  └──────────────────────┘         └──────────────────────┘              │
│           │                                 ▲                            │
│           │                                 │                            │
│           │         ┌───────────────────────┘                            │
│           │         │ Anti-Corruption Layer                              │
│           │         │ (Boundary Interface)                               │
│           │         │                                                    │
│           │         ▼                                                    │
│           │  ┌──────────────────────┐                                   │
│           │  │  User Domain         │                                   │
│           │  │  ─────────────────   │                                   │
│           │  │  User                │                                   │
│           │  │  Onboarding          │                                   │
│           │  │  Teacher Profile     │                                   │
│           └──│                      │                                   │
│              └──────────────────────┘                                   │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

### Relaciones entre Dominios

| Relación | Tipo DDD | Descripción |
|----------|----------|-------------|
| Term Delivery → Curriculum Management | Shared Kernel | Comparten Organization como raíz. CourseOffering referencia DidacticUnit |
| Term Delivery ← User Domain | Customer-Supplier | User Domain consume servicios de Term Delivery para asignar docentes |

### Justificación Arquitectónica

**¿Por qué separar Term Delivery de Curriculum Management?**

1. **Ciclos de vida diferentes**: El currículo cambia raramente (aprobación oficial), las ofertas cambian cada periodo
2. **Responsabilidades distintas**: Curriculum define estructura, Term Delivery define operación
3. **Usuarios diferentes**: Curriculum lo gestiona dirección académica, Term Delivery lo gestiona coordinación
4. **Escalabilidad**: Las ofertas crecen exponencialmente (periodos × secciones), el currículo es estable

**¿Por qué TeachingAssignment existe como entidad separada?**

1. **Boundary claro**: Permite que User Domain genere asignaciones sin conocer detalles de CourseOffering
2. **Auditoría**: Registra quién y cuándo se asignó un docente
3. **Flexibilidad futura**: Permite múltiples docentes por curso, co-docencia, etc.

**Alternativa considerada**: Colapsar TeachingAssignment en CourseOffering (solo `teacher_id`). Se descartó porque:
- Pierde trazabilidad de cuándo se asignó
- Dificulta escenarios de co-docencia futura
- Acopla User Domain directamente a CourseOffering

## Componentes e Interfaces

### 1. Modelos

#### Modelo AcademicPeriod
```ruby
# app/models/academic_period.rb
class AcademicPeriod < ApplicationRecord
  # Associations
  belongs_to :organization
  has_many :course_offerings, dependent: :restrict_with_error

  # Validations
  validates :name, presence: true
  validates :code, presence: true, uniqueness: { scope: :organization_id }
  validates :start_date, presence: true
  validates :end_date, presence: true
  validate :validate_date_coherence

  # Enums
  enum :status, { planned: 0, active: 1, finished: 2 }, default: :planned

  # Scopes
  scope :by_organization, ->(org_id) { where(organization_id: org_id) }
  scope :active_periods, -> { where(status: :active) }
  scope :recent_first, -> { order(start_date: :desc) }

  private

  def validate_date_coherence
    if start_date.present? && end_date.present? && start_date >= end_date
      errors.add(:end_date, "debe ser posterior a la fecha de inicio")
    end
  end
end
```

**Atributos**:
- `name` (string, requerido) - Nombre del periodo (ej: "Semestre 2026-I")
- `code` (string, requerido, único por organización) - Código del periodo (ej: "2026-1")
- `start_date` (date, requerido) - Fecha de inicio del periodo
- `end_date` (date, requerido) - Fecha de fin del periodo
- `status` (enum, default: planned) - Estado: planned, active, finished
- `description` (text, opcional) - Descripción adicional
- `organization_id` (foreign key, requerido)
- Timestamps: `created_at`, `updated_at`

**Justificación del Diseño**:
- Pertenece a Organization (Shared Kernel con Curriculum Management)
- Código único por organización permite periodos con mismo código en diferentes instituciones
- Enum para status proporciona estados claros y validados
- `dependent: :restrict_with_error` previene eliminación con ofertas asociadas

#### Modelo CourseOffering
```ruby
# app/models/course_offering.rb
class CourseOffering < ApplicationRecord
  # Associations
  belongs_to :academic_period
  belongs_to :didactic_unit
  has_one :teaching_assignment, dependent: :destroy

  # Delegations
  delegate :organization, to: :academic_period
  delegate :curriculum_plan, :modular_certification, to: :didactic_unit

  # Validations
  validates :section_code, presence: true
  validates :section_code, uniqueness: {
    scope: [:academic_period_id, :didactic_unit_id],
    message: "ya existe para esta unidad didáctica en este periodo"
  }
  validates :capacity, numericality: { greater_than: 0 }, allow_nil: true

  # Enums
  enum :modality, { in_person: 0, virtual: 1, hybrid: 2 }, default: :in_person

  # Scopes
  scope :for_period, ->(period_id) { where(academic_period_id: period_id) }
  scope :without_teacher, -> { left_joins(:teaching_assignment).where(teaching_assignments: { id: nil }) }
  scope :with_teacher, -> { joins(:teaching_assignment) }

  # Computed
  def full_code
    "#{didactic_unit.code}-#{section_code}"
  end

  def has_teacher?
    teaching_assignment.present?
  end
end
```

**Atributos**:
- `section_code` (string, requerido) - Código de sección (ej: "A", "B", "01")
- `capacity` (integer, opcional) - Capacidad máxima de estudiantes
- `modality` (enum) - Modalidad: in_person, virtual, hybrid
- `academic_period_id` (foreign key, requerido)
- `didactic_unit_id` (foreign key, requerido) - Referencia al currículo canónico
- Timestamps: `created_at`, `updated_at`

**Justificación del Diseño**:
- Referencia DidacticUnit del currículo canónico (no copia datos, solo referencia)
- Unicidad compuesta: mismo curso puede tener múltiples secciones, pero no secciones duplicadas
- `has_one :teaching_assignment` permite máximo un docente titular por oferta
- Scopes para filtrar ofertas con/sin docente asignado

#### Modelo TeachingAssignment
```ruby
# app/models/teaching_assignment.rb
class TeachingAssignment < ApplicationRecord
  # Associations
  belongs_to :course_offering
  belongs_to :user  # Referencia al dominio de usuarios

  # Validations
  validates :user_id, uniqueness: {
    scope: :course_offering_id,
    message: "ya está asignado a esta oferta de curso"
  }
  validate :course_offering_must_be_in_active_period, on: :create

  # Scopes
  scope :for_user, ->(user_id) { where(user_id: user_id) }
  scope :for_period, ->(period_id) { joins(:course_offering).where(course_offerings: { academic_period_id: period_id }) }

  private

  def course_offering_must_be_in_active_period
    unless course_offering&.academic_period&.active?
      errors.add(:course_offering, "debe estar en un periodo activo")
    end
  end
end
```

**Atributos**:
- `course_offering_id` (foreign key, requerido)
- `user_id` (foreign key, requerido) - Referencia al docente (User Domain)
- `assigned_at` (datetime) - Momento de la asignación
- Timestamps: `created_at`, `updated_at`

**Justificación del Diseño**:
- Entidad de integración entre Term Delivery y User Domain
- Solo almacena `user_id`, no gestiona datos del usuario
- Validación asegura que solo se asignen docentes a periodos activos
- `assigned_at` proporciona trazabilidad de cuándo se realizó la asignación

### 2. Servicios de Dominio

#### TeachingAssignmentService (Boundary Interface)
```ruby
# app/services/term_delivery/teaching_assignment_service.rb
module TermDelivery
  class TeachingAssignmentService
    class << self
      # Consulta ofertas disponibles para asignación
      # @param organization_id [Integer]
      # @param period_id [Integer, nil] opcional, filtra por periodo
      # @return [ActiveRecord::Relation<CourseOffering>]
      def available_offerings(organization_id:, period_id: nil)
        scope = CourseOffering
          .joins(:academic_period)
          .where(academic_periods: { organization_id: organization_id, status: :active })
          .without_teacher
          .includes(:didactic_unit, :academic_period)

        scope = scope.for_period(period_id) if period_id.present?
        scope
      end

      # Registra asignación docente (llamado desde User Domain durante onboarding)
      # @param course_offering_id [Integer]
      # @param user_id [Integer]
      # @return [TeachingAssignment, nil]
      def assign_teacher(course_offering_id:, user_id:)
        course_offering = CourseOffering.find_by(id: course_offering_id)
        return nil unless course_offering
        return nil if course_offering.has_teacher?

        TeachingAssignment.create(
          course_offering: course_offering,
          user_id: user_id,
          assigned_at: Time.current
        )
      end

      # Verifica si una oferta está disponible para asignación
      # @param course_offering_id [Integer]
      # @return [Boolean]
      def offering_available?(course_offering_id:)
        offering = CourseOffering
          .joins(:academic_period)
          .where(academic_periods: { status: :active })
          .without_teacher
          .find_by(id: course_offering_id)

        offering.present?
      end
    end
  end
end
```

**Justificación del Diseño**:
- Servicio de dominio que expone la interfaz para el User Domain
- Encapsula la lógica de asignación docente
- Valida reglas de negocio antes de crear asignación
- Retorna nil en caso de error (el User Domain decide cómo manejar)

### 3. Controladores

#### App::TermDelivery::BaseController
```ruby
# app/controllers/app/term_delivery/base_controller.rb
module App
  module TermDelivery
    class BaseController < App::BaseController
      before_action :require_admin!, except: [:index, :show]

      private

      def require_admin!
        unless current_user.admin?
          flash[:error] = "Acceso denegado. Se requieren privilegios de administrador."
          redirect_to app_dashboard_path
        end
      end
    end
  end
end
```

#### AcademicPeriodsController
```ruby
# app/controllers/app/term_delivery/academic_periods_controller.rb
module App
  module TermDelivery
    class AcademicPeriodsController < BaseController
      before_action :set_organization
      before_action :set_academic_period, only: [:show, :edit, :update, :destroy]

      def index
        @academic_periods = @organization.academic_periods.recent_first
      end

      def show
        @course_offerings = @academic_period.course_offerings
          .includes(:didactic_unit, :teaching_assignment)
        @statistics = calculate_statistics
      end

      def new
        @academic_period = @organization.academic_periods.build
      end

      def create
        @academic_period = @organization.academic_periods.build(academic_period_params)
        if @academic_period.save
          redirect_to app_term_delivery_organization_academic_period_path(@organization, @academic_period),
                      notice: "Periodo académico creado exitosamente."
        else
          render :new, status: :unprocessable_entity
        end
      end

      def edit; end

      def update
        if @academic_period.update(academic_period_params)
          redirect_to app_term_delivery_organization_academic_period_path(@organization, @academic_period),
                      notice: "Periodo académico actualizado exitosamente."
        else
          render :edit, status: :unprocessable_entity
        end
      end

      def destroy
        if @academic_period.destroy
          redirect_to app_term_delivery_organization_academic_periods_path(@organization),
                      notice: "Periodo académico eliminado."
        else
          redirect_to app_term_delivery_organization_academic_period_path(@organization, @academic_period),
                      alert: "No se puede eliminar: existen ofertas de cursos asociadas."
        end
      end

      private

      def set_organization
        @organization = Organization.find(params[:organization_id])
      end

      def set_academic_period
        @academic_period = @organization.academic_periods.find(params[:id])
      end

      def academic_period_params
        params.require(:academic_period).permit(:name, :code, :start_date, :end_date, :status, :description)
      end

      def calculate_statistics
        offerings = @academic_period.course_offerings
        {
          total_offerings: offerings.count,
          with_teacher: offerings.with_teacher.count,
          without_teacher: offerings.without_teacher.count,
          total_capacity: offerings.sum(:capacity),
          by_modality: offerings.group(:modality).count
        }
      end
    end
  end
end
```

#### CourseOfferingsController
```ruby
# app/controllers/app/term_delivery/course_offerings_controller.rb
module App
  module TermDelivery
    class CourseOfferingsController < BaseController
      before_action :set_academic_period
      before_action :set_course_offering, only: [:show, :edit, :update, :destroy]

      def index
        @course_offerings = @academic_period.course_offerings
          .includes(:didactic_unit, :teaching_assignment)
      end

      def show; end

      def new
        @course_offering = @academic_period.course_offerings.build
        @available_didactic_units = available_didactic_units
      end

      def create
        @course_offering = @academic_period.course_offerings.build(course_offering_params)
        if @course_offering.save
          redirect_to app_term_delivery_academic_period_course_offering_path(@academic_period, @course_offering),
                      notice: "Oferta de curso creada exitosamente."
        else
          @available_didactic_units = available_didactic_units
          render :new, status: :unprocessable_entity
        end
      end

      def edit
        @available_didactic_units = available_didactic_units
      end

      def update
        if @course_offering.update(course_offering_params)
          redirect_to app_term_delivery_academic_period_course_offering_path(@academic_period, @course_offering),
                      notice: "Oferta de curso actualizada exitosamente."
        else
          @available_didactic_units = available_didactic_units
          render :edit, status: :unprocessable_entity
        end
      end

      def destroy
        if @course_offering.destroy
          redirect_to app_term_delivery_academic_period_path(@academic_period),
                      notice: "Oferta de curso eliminada."
        else
          redirect_to app_term_delivery_academic_period_course_offering_path(@academic_period, @course_offering),
                      alert: "No se puede eliminar: existe asignación docente asociada."
        end
      end

      private

      def set_academic_period
        @academic_period = AcademicPeriod.find(params[:academic_period_id])
      end

      def set_course_offering
        @course_offering = @academic_period.course_offerings.find(params[:id])
      end

      def course_offering_params
        params.require(:course_offering).permit(:didactic_unit_id, :section_code, :capacity, :modality)
      end

      def available_didactic_units
        # Obtiene unidades didácticas de planes activos de la organización
        DidacticUnit
          .joins(curriculum_plan: { academic_program: :organization })
          .where(organizations: { id: @academic_period.organization_id })
          .where(curriculum_plans: { active: true })
          .includes(:modular_certification, :curriculum_plan)
          .order('curriculum_plans.name, modular_certifications.position, didactic_units.code')
      end
    end
  end
end
```

### 4. Vistas

#### Estructura de Layout
```
app/views/app/term_delivery/
├── academic_periods/
│   ├── index.html.erb
│   ├── show.html.erb
│   ├── new.html.erb
│   ├── edit.html.erb
│   ├── _form.html.erb
│   ├── _period_card.html.erb
│   └── _statistics.html.erb
├── course_offerings/
│   ├── index.html.erb
│   ├── show.html.erb
│   ├── new.html.erb
│   ├── edit.html.erb
│   ├── _form.html.erb
│   ├── _offering_card.html.erb
│   └── _didactic_unit_selector.html.erb
└── shared/
    └── _breadcrumbs.html.erb
```

## Modelos de Datos

### Esquema de Base de Datos

```ruby
# db/migrate/XXXXXX_create_term_delivery_tables.rb

create_table :academic_periods do |t|
  t.string :name, null: false
  t.string :code, null: false
  t.date :start_date, null: false
  t.date :end_date, null: false
  t.integer :status, default: 0, null: false
  t.text :description
  t.references :organization, null: false, foreign_key: true
  t.timestamps

  t.index [:organization_id, :code], unique: true
  t.index [:organization_id, :status]
  t.index :start_date
end

create_table :course_offerings do |t|
  t.string :section_code, null: false
  t.integer :capacity
  t.integer :modality, default: 0, null: false
  t.references :academic_period, null: false, foreign_key: true
  t.references :didactic_unit, null: false, foreign_key: true
  t.timestamps

  t.index [:academic_period_id, :didactic_unit_id, :section_code], unique: true, name: 'idx_course_offerings_unique'
  t.index :didactic_unit_id
end

create_table :teaching_assignments do |t|
  t.references :course_offering, null: false, foreign_key: true
  t.references :user, null: false, foreign_key: true
  t.datetime :assigned_at, null: false
  t.timestamps

  t.index [:course_offering_id], unique: true  # Solo un docente por oferta
  t.index :user_id
end
```

### Diagrama de Relaciones

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    CURRICULUM MANAGEMENT (Canónico)                      │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  Organization ──┬──► AcademicProgram ──► CurriculumPlan                 │
│       │         │                              │                         │
│       │         │                              ▼                         │
│       │         │                    ModularCertification                │
│       │         │                              │                         │
│       │         │                              ▼                         │
│       │         │                        DidacticUnit ◄─────────┐       │
│       │         │                                               │       │
├───────┼─────────┼───────────────────────────────────────────────┼───────┤
│       │         │         TERM DELIVERY (Operativo)             │       │
│       │         │                                               │       │
│       │         └──► AcademicPeriod ──► CourseOffering ─────────┘       │
│       │                                       │                          │
│       └───────────────────────────────────────┤                          │
│                                               ▼                          │
│                                      TeachingAssignment                  │
│                                               │                          │
├───────────────────────────────────────────────┼──────────────────────────┤
│                    USER DOMAIN                │                          │
│                                               ▼                          │
│                                             User                         │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

## Manejo de Errores

### Errores de Validación
- Validaciones a nivel de modelo con mensajes en español
- Retroalimentación de validación usando estados de error de Aurora16
- Visualización de errores en línea con Turbo Frames

### Restricciones de Eliminación
```ruby
# Cuando la eliminación falla debido a asociaciones
rescue ActiveRecord::DeleteRestrictionError => e
  flash[:error] = "No se puede eliminar: existen registros asociados"
  redirect_back fallback_location: root_path
end
```

### Errores de Asignación Docente
```ruby
# En TeachingAssignmentService
def assign_teacher(course_offering_id:, user_id:)
  # Retorna nil si:
  # - La oferta no existe
  # - La oferta ya tiene docente
  # - El periodo no está activo
end
```

## Estrategia de Pruebas

### Pruebas de Modelos
- Validaciones de AcademicPeriod (fechas, unicidad de código)
- Validaciones de CourseOffering (unicidad compuesta)
- Validaciones de TeachingAssignment (periodo activo)
- Scopes y métodos de consulta

### Pruebas de Servicios
- TeachingAssignmentService.available_offerings
- TeachingAssignmentService.assign_teacher
- Casos de error y edge cases

### Pruebas de Controladores
- Autorización admin
- Operaciones CRUD
- Manejo de errores

## Consideraciones de Seguridad

### Autorización
- Operaciones de escritura solo para admin
- Acceso de lectura para usuarios autenticados
- TeachingAssignmentService valida permisos internamente

### Integridad de Datos
- Foreign keys aseguran integridad referencial
- Validaciones previenen estados inválidos
- Restricciones de eliminación protegen datos relacionados

## Consideraciones de Rendimiento

### Optimización de Consultas
```ruby
# Carga eficiente de ofertas con relaciones
CourseOffering
  .includes(:didactic_unit, :teaching_assignment, academic_period: :organization)
  .for_period(period_id)
```

### Índices
- Índices compuestos para consultas frecuentes
- Índice en start_date para ordenamiento
- Índice en status para filtrado

## Integración con User Domain

### Flujo de Onboarding Docente

```
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│   User Domain   │     │  Term Delivery  │     │   Curriculum    │
│                 │     │                 │     │   Management    │
└────────┬────────┘     └────────┬────────┘     └────────┬────────┘
         │                       │                       │
         │  1. Consulta ofertas  │                       │
         │  disponibles          │                       │
         │──────────────────────►│                       │
         │                       │  2. Obtiene info      │
         │                       │  de DidacticUnit      │
         │                       │──────────────────────►│
         │                       │◄──────────────────────│
         │◄──────────────────────│                       │
         │  Lista de ofertas     │                       │
         │                       │                       │
         │  3. Docente selecciona│                       │
         │  oferta durante       │                       │
         │  onboarding           │                       │
         │                       │                       │
         │  4. Registra          │                       │
         │  asignación           │                       │
         │──────────────────────►│                       │
         │                       │                       │
         │◄──────────────────────│                       │
         │  Confirmación         │                       │
         │                       │                       │
```

### Contrato de Integración

```ruby
# User Domain llama a estos métodos:

# 1. Obtener ofertas disponibles
TermDelivery::TeachingAssignmentService.available_offerings(
  organization_id: organization.id,
  period_id: current_period.id  # opcional
)
# => ActiveRecord::Relation<CourseOffering>

# 2. Verificar disponibilidad
TermDelivery::TeachingAssignmentService.offering_available?(
  course_offering_id: offering.id
)
# => Boolean

# 3. Registrar asignación
TermDelivery::TeachingAssignmentService.assign_teacher(
  course_offering_id: offering.id,
  user_id: teacher.id
)
# => TeachingAssignment | nil
```

## Mejoras Futuras

1. **Co-docencia**: Permitir múltiples docentes por oferta
2. **Horarios**: Agregar gestión de horarios y aulas
3. **Inscripciones**: Integrar con dominio de estudiantes
4. **Clonación de Periodos**: Copiar ofertas de un periodo a otro
5. **Reportes**: Estadísticas de ocupación y asignación
6. **Notificaciones**: Alertar sobre ofertas sin docente

