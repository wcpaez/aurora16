# Product Overview

Aurora16 es una aplicación web para gestión curricular y planificación académica de instituciones educativas técnicas.

## Propósito
- Gestión de planes curriculares y certificaciones modulares
- Administración de períodos académicos y ofertas de cursos
- Asignación de docentes a cursos
- Generación automática de sílabos con IA
- Sistema de pagos y control de acceso por límite de cursos

## Módulos Principales

### Admin - Curriculum Management
Gestión de la estructura curricular:
- **Organizations**: Instituciones educativas (con logo via Active Storage)
- **Academic Programs**: Programas de estudio (carreras técnicas) con competencias específicas, de empleabilidad y ámbitos de desempeño (JSONB)
- **Curriculum Plans**: Planes curriculares con vigencia temporal (active_from/active_until)
- **Modular Certifications**: Certificaciones modulares dentro de un plan (ordenadas por position)
- **Didactic Units**: Unidades didácticas (cursos) con:
  - Créditos teóricos y prácticos
  - Horas teóricas y prácticas
  - Tipo de capacidad (técnica o empleabilidad)
  - Indicadores de logro (JSONB array)

### Admin - Term Delivery
Gestión de la ejecución académica:
- **Academic Periods**: Semestres/ciclos académicos con:
  - Fechas de inicio y fin
  - Estado (planned, active, finished)
  - Asociados a una organización
- **Course Offerings**: Ofertas de cursos por período (secciones) con:
  - Código de sección
  - Modalidad (presencial, virtual, híbrida)
  - Capacidad de estudiantes
  - Múltiples docentes asignados

### Admin - Users & Payments
Gestión de usuarios y pagos:
- **Users**: Gestión de usuarios con:
  - Rol admin/docente
  - Límite de cursos activos (active_courses_limit)
  - Fecha de expiración de acceso (access_expires_at)
  - Último curso activo (last_active_course)
- **Payments**: Registro de pagos con:
  - Monto, método de pago, fecha
  - Asociados a un usuario

### App (Usuarios/Docentes)
Funcionalidades para docentes:
- **Dashboard**: Vista principal con cursos activos y finalizados
- **Courses (Teaching Assignments)**: Gestión de cursos asignados con:
  - Wizard de creación en 3 pasos
  - Información del instructor (nombre formal, email laboral, turno)
  - Estado activo/finalizado
  - Límite de cursos activos por usuario
- **Syllabus**: Generación automática de sílabos con IA:
  - 10 secciones estructuradas (información general, sumilla, competencias, etc.)
  - Cronograma semanal (hasta 18 semanas)
  - Estados: draft/finalized
  - Regeneración de secciones individuales
  - Edición de información del instructor

## Arquitectura de Datos

### Jerarquía Curricular
```
Organization (Institución)
├── Academic Programs (Carreras)
│   └── Curriculum Plans (Planes Curriculares)
│       ├── Modular Certifications (Módulos)
│       │   └── Didactic Units (Unidades Didácticas)
│       └── Didactic Units (Unidades transversales)
└── Academic Periods (Períodos Académicos)
    └── Course Offerings (Ofertas de Curso/Secciones)
        └── Teaching Assignments (Asignaciones Docentes)
            ├── User (Docente)
            └── Syllabus (Sílabo)
                ├── Syllabus Sections (10 secciones)
                └── Syllabus Weeks (Cronograma semanal)
```

### Relaciones Clave

**Organization** (1:N)
- `has_many :academic_programs`
- `has_many :academic_periods`
- `has_one_attached :logo` (Active Storage)
- `has_one_attached :syllabus_template` (Active Storage)

**Academic Program** (N:1 Organization, 1:N Curriculum Plans)
- `belongs_to :organization`
- `has_many :curriculum_plans`
- JSONB: `specific_competencies`, `employability_competencies`, `performance_scopes`

**Curriculum Plan** (N:1 Academic Program, 1:N Modular Certifications, 1:N Didactic Units)
- `belongs_to :academic_program`
- `has_many :modular_certifications`
- `has_many :didactic_units` (puede tener unidades sin módulo)

**Modular Certification** (N:1 Curriculum Plan, 1:N Didactic Units)
- `belongs_to :curriculum_plan`
- `has_many :didactic_units`
- Ordenadas por `position`

**Didactic Unit** (N:1 Modular Certification, N:1 Curriculum Plan, 1:N Course Offerings)
- `belongs_to :modular_certification`
- `belongs_to :curriculum_plan`
- `has_many :course_offerings`
- Enum: `capacity_type` (technical, employability)
- JSONB: `indicators` (array de indicadores de logro)

**Academic Period** (N:1 Organization, 1:N Course Offerings)
- `belongs_to :organization`
- `has_many :course_offerings`
- Enum: `status` (planned, active, finished)

**Course Offering** (N:1 Academic Period, N:1 Didactic Unit, 1:N Teaching Assignments)
- `belongs_to :academic_period`
- `belongs_to :didactic_unit`
- `has_many :teaching_assignments`
- Enum: `modality` (in_person, virtual, hybrid)
- Delegations: `organization`, `curriculum_plan`, `modular_certification`

**Teaching Assignment** (N:1 Course Offering, N:1 User, 1:1 Syllabus)
- `belongs_to :course_offering`
- `belongs_to :user`
- `has_one :syllabus`
- Campos: `formal_name`, `work_email`, `shift`, `finished`
- Validaciones: no duplicar asignaciones activas, solo períodos activos

**User** (1:N Teaching Assignments, 1:N Payments)
- Devise + OmniAuth (Google)
- `has_many :teaching_assignments`
- `has_many :payments`
- `belongs_to :last_active_course` (Teaching Assignment)
- Campos: `admin`, `active_courses_limit` (default: 1), `access_expires_at`

**Syllabus** (1:1 Teaching Assignment, 1:N Syllabus Sections, 1:N Syllabus Weeks)
- `belongs_to :teaching_assignment` (unique)
- `has_many :syllabus_sections` (10 secciones)
- `has_many :syllabus_weeks` (cronograma)
- `has_one_attached :generated_document` (Active Storage)
- Enum: `status` (pending, generating, completed, failed)
- Enum: `review_status` (draft, finalized)

**Syllabus Section** (N:1 Syllabus)
- `belongs_to :syllabus`
- Enum: `section_type` (10 tipos: general_info, summary, competency_unit, etc.)
- Enum: `status` (pending, generating, completed, error)
- Ordenadas por `position`

**Syllabus Week** (N:1 Syllabus)
- `belongs_to :syllabus`
- Enum: `week_type` (regular, recovery_process, recovery_evaluation)
- Campos: `week_number` (1-18), `start_date`, `end_date`
- Campos de contenido: `capacity_indicator`, `learning_session`, `content_description`, `session_indicators`, `evaluation_instrument`

**Payment** (N:1 User)
- `belongs_to :user`
- Campos: `amount`, `payment_method`, `payment_date`, `notes`
- Payment methods: yape, efectivo, transferencia, otro

## Roles de Usuario
- **Admin**: Acceso completo a gestión curricular y de períodos
- **User (Docente)**: Acceso a sus cursos asignados

## Control de Acceso
- **Límite de cursos activos**: Cada usuario tiene un `active_courses_limit` (default: 1)
- **Expiración de acceso**: Campo `access_expires_at` para controlar vigencia
- **Último curso activo**: `last_active_course_id` para quick access después del login
- **Validaciones**: No se pueden crear más cursos si se alcanza el límite (validado en UI, no en modelo)

## Autenticación
- Devise con confirmación por email
- Google OAuth2 para login social
- OAuth users skip confirmation (pre-verified)

## Características Técnicas
- Rails 8.1 con Hotwire (Turbo + Stimulus)
- PostgreSQL con múltiples bases de datos
- Solid Queue/Cache/Cable
- Active Storage con S3
- Sentry para monitoreo
- Docker + Kamal para deployment
- PWA ready
- Mission Control Jobs para monitoreo de jobs

## Generación de Sílabos con IA
- **Wizard de 3 pasos**: Selección de organización → programa → período/oferta
- **Estructura de 10 secciones**: Información general, sumilla, competencias, capacidades, cronograma, metodología, recursos, evaluación, instrumentos, bibliografía
- **Cronograma semanal**: Hasta 18 semanas con tipos (regular, recuperación proceso, recuperación evaluación)
- **Estados**: pending → generating → completed/failed (generación), draft → finalized (revisión)
- **Regeneración**: Posibilidad de regenerar secciones individuales
- **Edición**: Información del instructor editable (nombre formal, email laboral, turno)
- **Validación**: Solo editable en estado draft y curso activo

## Sistema de Pagos
- Registro de pagos por usuario
- Métodos: yape, efectivo, transferencia, otro
- Tracking de fecha de expiración de acceso
- Helpers: `access_expires_soon?`, `access_expired?`

## Idioma
- Interfaz únicamente en español (es)
- NO generar traducciones en inglés - solo modificar `config/locales/es.yml`
- Timezone: Lima (America/Lima)
