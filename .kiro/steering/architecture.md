# Architecture & Data Model

Arquitectura completa de datos y relaciones de Aurora16.

## Diagrama de Relaciones

```
Organization (Institución Educativa)
├── logo (Active Storage)
├── syllabus_template (Active Storage)
├── Academic Programs (1:N)
│   ├── specific_competencies (JSONB)
│   ├── employability_competencies (JSONB)
│   ├── performance_scopes (JSONB)
│   └── Curriculum Plans (1:N)
│       ├── active_from, active_until (vigencia)
│       ├── Modular Certifications (1:N)
│       │   ├── position (ordenamiento)
│       │   └── Didactic Units (1:N)
│       │       ├── capacity_type (technical/employability)
│       │       ├── indicators (JSONB array)
│       │       ├── theoretical_credits, practical_credits
│       │       ├── theoretical_hours, practical_hours
│       │       └── Course Offerings (1:N) ──┐
│       └── Didactic Units (1:N) ─────────────┘
│           (unidades sin módulo específico)
│
└── Academic Periods (1:N)
    ├── status (planned/active/finished)
    ├── start_date, end_date
    └── Course Offerings (1:N)
        ├── section_code
        ├── modality (in_person/virtual/hybrid)
        ├── capacity
        └── Teaching Assignments (1:N)
            ├── User (N:1) ──────────────────┐
            │   ├── admin (boolean)          │
            │   ├── active_courses_limit     │
            │   ├── access_expires_at        │
            │   ├── last_active_course_id ───┘
            │   └── Payments (1:N)
            │       ├── amount
            │       ├── payment_method
            │       ├── payment_date
            │       └── notes
            ├── formal_name, work_email, shift
            ├── finished (boolean)
            └── Syllabus (1:1)
                ├── status (pending/generating/completed/failed)
                ├── review_status (draft/finalized)
                ├── start_date, end_date, academic_approach
                ├── generated_document (Active Storage)
                ├── Syllabus Sections (1:N)
                │   ├── section_type (10 tipos)
                │   ├── position
                │   ├── status
                │   └── content (text)
                └── Syllabus Weeks (1:N)
                    ├── week_number (1-18)
                    ├── week_type (regular/recovery_process/recovery_evaluation)
                    ├── start_date, end_date
                    ├── capacity_indicator
                    ├── learning_session
                    ├── content_description
                    ├── session_indicators
                    └── evaluation_instrument
```

## Modelos y Responsabilidades

### Organization
**Propósito**: Institución educativa (IEST, universidad, etc.)

**Campos clave**:
- `name` (string, unique, required)
- `description` (text)
- `active` (boolean)
- `logo` (Active Storage attachment)
- `syllabus_template` (Active Storage attachment)

**Relaciones**:
- `has_many :academic_programs`
- `has_many :academic_periods`

**Validaciones**:
- Logo: PNG/JPG/JPEG/SVG, max 5MB
- Syllabus template: .docx, max 10MB

---

### Academic Program
**Propósito**: Carrera técnica o programa de estudios

**Campos clave**:
- `name`, `code` (unique)
- `description` (text)
- `graduation_profile` (text)
- `specific_competencies` (JSONB array, default: [])
- `employability_competencies` (JSONB array, default: [])
- `performance_scopes` (JSONB array, default: [])
- `active` (boolean, default: true)

**Relaciones**:
- `belongs_to :organization`
- `has_many :curriculum_plans`

**Validaciones**:
- `name`, `code`, `organization`: presence
- `code`: uniqueness

**Scopes**:
- `active`
- `by_organization(org_id)`

**Métodos**:
- `specific_competencies`, `employability_competencies`, `performance_scopes`: return super || []

---

### Curriculum Plan
**Propósito**: Plan curricular con vigencia temporal

**Campos clave**:
- `name`
- `duration_years`, `total_credits`
- `active_from`, `active_until` (vigencia)
- `approval_date` (date)
- `approved_by` (string)
- `active` (boolean, default: false)

**Relaciones**:
- `belongs_to :academic_program`
- `has_many :modular_certifications`
- `has_many :didactic_units`

**Validaciones**:
- `name`, `duration_years`, `total_credits`, `active_from`, `active_until`: presence
- `duration_years`, `total_credits`: numericality greater_than 0
- `active_until` > `active_from`

**Scopes**:
- `active`, `historical`
- `for_program(program_id)`

---

### Modular Certification
**Propósito**: Módulo certificable dentro de un plan curricular

**Campos clave**:
- `name`
- `competencies` (text)
- `duration_hours` (integer)
- `position` (ordenamiento, unique per plan)

**Relaciones**:
- `belongs_to :curriculum_plan`
- `has_many :didactic_units`

**Validaciones**:
- `name`, `position`: presence
- `position`: uniqueness scoped to curriculum_plan_id

**Default scope**: `order(position: :asc)`

---

### Didactic Unit
**Propósito**: Unidad didáctica (curso/asignatura)

**Campos clave**:
- `name`, `code` (unique per plan)
- `capacity_type` (enum: technical, employability, default: technical)
- `capacity_description` (text)
- `theoretical_credits`, `practical_credits` (default: 0)
- `theoretical_hours`, `practical_hours` (default: 0)
- `credits`, `total_hours` (calculados)
- `recommended_semester` (integer)
- `indicators` (JSONB array: [{description, contents}], default: [])

**Relaciones**:
- `belongs_to :modular_certification`
- `belongs_to :curriculum_plan`
- `has_many :course_offerings`

**Validaciones**:
- `name`, `code`, `capacity_type`: presence
- `code`: uniqueness scoped to curriculum_plan_id
- `theoretical_credits`, `practical_credits`, `theoretical_hours`, `practical_hours`: numericality >= 0, allow_nil

**Callbacks**:
- `before_save :calculate_totals` (suma créditos y horas)

**Métodos**:
- `indicators`: returns super || []
- `indicators_attributes=(attributes)`: helper para form params

---

### Academic Period
**Propósito**: Período académico (semestre, ciclo)

**Campos clave**:
- `name`, `code` (unique per organization)
- `description` (text)
- `start_date`, `end_date`
- `status` (enum: planned, active, finished, default: planned)

**Relaciones**:
- `belongs_to :organization`
- `has_many :course_offerings`

**Validaciones**:
- `name`, `code`, `start_date`, `end_date`: presence
- `end_date` > `start_date`

**Scopes**:
- `by_organization(org_id)`
- `active_periods`
- `recent_first`: order by start_date desc

---

### Course Offering
**Propósito**: Oferta de curso en un período (sección)

**Campos clave**:
- `section_code` (unique per period + didactic_unit)
- `modality` (enum: in_person, virtual, hybrid, default: in_person)
- `capacity` (integer, allow_nil)

**Relaciones**:
- `belongs_to :academic_period`
- `belongs_to :didactic_unit`
- `has_many :teaching_assignments` (dependent: destroy)

**Delegations**:
- `organization` (via academic_period)
- `curriculum_plan`, `modular_certification` (via didactic_unit)

**Validaciones**:
- `section_code`: presence, uniqueness scoped to academic_period_id + didactic_unit_id
- `capacity`: numericality greater_than 0, allow_nil

**Scopes**:
- `for_period(period_id)`

**Métodos**:
- `full_code`: "#{didactic_unit.code}-#{section_code}"
- `teachers_count`: teaching_assignments.count
- `teachers`: teaching_assignments.includes(:user).map(&:user)

---

### Teaching Assignment
**Propósito**: Asignación de un docente a una oferta de curso

**Campos clave**:
- `formal_name`, `work_email`, `shift` (info del instructor)
- `finished` (boolean, default: false)
- `assigned_at` (datetime)

**Relaciones**:
- `belongs_to :course_offering`
- `belongs_to :user`
- `has_one :syllabus`

**Delegations**:
- `organization`, `didactic_unit`, `academic_period` (via course_offering)
- `name` (to organization, didactic_unit, academic_period with prefix)

**Validaciones**:
- No duplicar asignaciones activas para la misma oferta (unique index where finished = false)
- Solo períodos activos (on create)
- `work_email` formato válido (allow_blank)

**Scopes**:
- `for_user`, `for_period`
- `active`: no finished y período activo
- `finished`: finished o período finished

**Métodos**:
- `active?`, `finished?`
- `display_shift`, `display_formal_name`, `display_work_email` (fallback a user data)
- `display_name` (returns didactic_unit_name)
- `mark_as_finished!`

---

### User
**Propósito**: Usuario del sistema (admin o docente)

**Campos clave**:
- `email`, `first_name`, `last_name`
- `admin` (boolean, default: false)
- `active_courses_limit` (integer, default: 1)
- `access_expires_at` (datetime)
- `provider`, `uid` (OAuth)
- `encrypted_password`, `reset_password_token`, `reset_password_sent_at`
- `remember_created_at`
- `confirmation_token`, `confirmed_at`, `confirmation_sent_at`, `unconfirmed_email`

**Relaciones**:
- `has_many :teaching_assignments`
- `has_many :payments`
- `belongs_to :last_active_course` (Teaching Assignment, optional, on_delete: nullify)

**Devise modules**:
- database_authenticatable, registerable, recoverable, rememberable, validatable
- confirmable, omniauthable (google_oauth2)

**Scopes**:
- `admins`, `non_admins`

**Métodos**:
- `self.from_omniauth(auth)`: OAuth user creation/retrieval (skip_confirmation!)
- `full_name`, `display_name`
- `admin?`, `make_admin!`, `revoke_admin!`
- `active_courses_count`, `can_create_more_courses?`, `remaining_course_slots`
- `access_expires_soon?`, `access_expired?`
- `update_last_active_course!(teaching_assignment)`

**Validaciones**:
- `active_courses_limit`: numericality greater_than 0, only_integer

---

### Payment
**Propósito**: Registro de pagos de usuarios

**Campos clave**:
- `amount` (decimal, precision: 10, scale: 2)
- `payment_method` (string: yape, efectivo, transferencia, otro)
- `payment_date` (date)
- `notes` (text)

**Relaciones**:
- `belongs_to :user`

**Validaciones**:
- `amount`: presence, numericality greater_than 0
- `payment_method`: presence, inclusion in PAYMENT_METHODS
- `payment_date`: presence

**Scopes**:
- `recent`: order by payment_date desc
- `by_year(year)`: filter by year

**Métodos**:
- `formatted_amount`: "S/ XX.XX"

**Constantes**:
- `PAYMENT_METHODS`: %w[yape efectivo transferencia otro]

---

### Syllabus
**Propósito**: Sílabo generado para un curso

**Campos clave**:
- `status` (enum: pending, generating, completed, failed)
- `review_status` (enum: draft, finalized)
- `start_date`, `end_date`
- `academic_approach` (text, max 2000 chars)
- `llm_model` (string)
- `generation_duration_seconds` (integer)
- `completed_at` (datetime)
- `generated_document` (Active Storage attachment)

**Relaciones**:
- `belongs_to :teaching_assignment` (unique)
- `has_many :syllabus_sections` (10 secciones)
- `has_many :syllabus_weeks` (cronograma)

**Delegations**:
- `didactic_unit`, `course_offering`, `academic_period`, `user`, `organization`

**Métodos**:
- `editable?`: draft y curso activo
- `finalize!`: marca como finalized
- `current_week_number`: calcula semana actual basado en fechas
- `to_document_data`: serializa datos para generación de documento

---

### Syllabus Section
**Propósito**: Sección del sílabo (10 tipos)

**Campos clave**:
- `section_type` (enum: 10 tipos)
  - general_info, summary, competency_unit, capabilities
  - weekly_schedule, methodology, resources, evaluation
  - evaluation_instruments, bibliography
- `position` (integer)
- `status` (enum: pending, generating, completed, error)
- `content` (text)
- `error_message` (text)
- `generated_at` (datetime)
- `edited_at` (datetime)

**Relaciones**:
- `belongs_to :syllabus`

**Validaciones**:
- `section_type` único por sílabo

**Scope**: `ordered` (por position)

---

### Syllabus Week
**Propósito**: Semana del cronograma del sílabo

**Campos clave**:
- `week_number` (1-18, unique per syllabus)
- `week_type` (enum: regular, recovery_process, recovery_evaluation)
- `start_date`, `end_date`
- `capacity_indicator` (text)
- `learning_session` (string)
- `content_description` (text)
- `session_indicators` (text)
- `evaluation_instrument` (string)
- `edited_at` (datetime)

**Relaciones**:
- `belongs_to :syllabus`

**Validaciones**:
- `end_date` > `start_date`
- `week_number` entre 1 y 18

**Scopes**:
- `ordered`, `regular_weeks`, `recovery_weeks`

---

## Flujos de Datos Principales

### Flujo de Creación Curricular (Admin)
1. Crear **Organization**
2. Crear **Academic Program** (con competencias JSONB)
3. Crear **Curriculum Plan** (con vigencia)
4. Crear **Modular Certifications** (ordenadas)
5. Crear **Didactic Units** (con indicadores JSONB)

### Flujo de Gestión de Períodos (Admin)
1. Crear **Academic Period** (con fechas y estado)
2. Crear **Course Offerings** (secciones de cursos)
3. Asignar docentes → crear **Teaching Assignments**

### Flujo de Docente (App)
1. Login (Devise/OAuth)
2. Ver **Dashboard** con cursos activos/finalizados
3. Crear nuevo curso (wizard):
   - Paso 1: Seleccionar organización
   - Paso 2: Seleccionar programa académico
   - Paso 3: Seleccionar período y oferta de curso
   - Resultado: **Teaching Assignment** creado
4. Generar **Syllabus**:
   - Crear sílabo (fecha inicio, enfoque académico)
   - Sistema genera 10 **Syllabus Sections** + **Syllabus Weeks**
   - Docente puede regenerar secciones individuales
   - Editar información del instructor
   - Finalizar sílabo (draft → finalized)

### Flujo de Pagos (Admin)
1. Ver lista de usuarios
2. Registrar **Payment** para usuario
3. Sistema actualiza `access_expires_at` del usuario
4. Control de límite de cursos activos

---

## Consideraciones de Diseño

### Separación de Responsabilidades
- **Curriculum Management**: Estructura académica (qué se enseña)
- **Term Delivery**: Ejecución académica (cuándo y cómo se enseña)
- **App**: Experiencia del docente (gestión de cursos y sílabos)

### Validaciones de Negocio
- No se pueden eliminar entidades con dependencias (restrict_with_error)
- Solo períodos activos permiten crear asignaciones
- Usuarios tienen límite de cursos activos
- Sílabos solo editables en draft y curso activo

### Optimizaciones
- Delegations para evitar N+1 queries
- Scopes para queries comunes
- Default scopes para ordenamiento automático
- JSONB para datos estructurados flexibles

### Seguridad
- Admin role check en controllers
- Validación de ownership en Teaching Assignments
- Confirmación de email (excepto OAuth)
- Restrict delete con dependencias
