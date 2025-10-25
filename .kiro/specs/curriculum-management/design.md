# Sistema de Gestión Curricular - Documento de Diseño

## Resumen

El Sistema de Gestión Curricular proporciona una solución integral para gestionar la estructura académica completa de instituciones educativas. Maneja la jerarquía canónica desde el nivel de organización hasta las unidades didácticas individuales, garantizando la integridad estructural del currículo académico.

El sistema permite a los administradores crear, gestionar y visualizar la estructura académica completa incluyendo organizaciones, programas académicos, planes de estudio, módulos certificables y unidades didácticas.

## Arquitectura

### Arquitectura del Modelo de Datos

El sistema sigue una estructura jerárquica estricta con relaciones padre-hijo claras:

```
Organización (Raíz)
  └── Programa Académico
      └── Plan de Estudios
          └── Módulo Certificable
              └── Unidad Didáctica
```

**Decisión de Diseño**: Utilizamos un modelo relacional normalizado en lugar de conjuntos anidados o rutas materializadas porque:
- La jerarquía está fija en 5 niveles (profundidad predecible)
- Las actualizaciones son principalmente administrativas (no de alta frecuencia)
- Las consultas necesitan recorrer la jerarquía tanto hacia arriba como hacia abajo
- Las restricciones de clave foránea proporcionan integridad referencial

### Arquitectura de Control de Acceso

**Decisión de Diseño**: Control de acceso basado en roles (RBAC) usando un simple flag booleano (`user.admin`) en lugar de un sistema de permisos complejo porque:
- Solo se necesitan dos roles: Admin y Usuario Regular
- Todas las operaciones de gestión curricular requieren privilegios de admin
- Las operaciones de lectura están disponibles para todos los usuarios autenticados
- La expansión futura puede agregar permisos granulares si es necesario

### Arquitectura de Almacenamiento de Archivos

**Decisión de Diseño**: Usar Active Storage con backends de almacenamiento en la nube (compatible con S3) para los logos de organizaciones porque:
- Integración nativa de Rails 8 con Active Storage
- Generación automática de variantes para diferentes tamaños
- Listo para CDN para rendimiento en producción
- Soporta múltiples backends de almacenamiento (local, S3, GCS, Azure)

## Componentes e Interfaces

### 1. Modelos

#### Modelo Organization
```ruby
# app/models/organization.rb
class Organization < ApplicationRecord
  has_one_attached :logo
  has_many :academic_programs, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: true
  validates :logo, content_type: ['image/png', 'image/jpg', 'image/jpeg', 'image/svg+xml'],
                   size: { less_than: 5.megabytes }
end
```

**Atributos**:
- `name` (string, requerido, único) - Nombre de la organización
- `description` (text, opcional) - Descripción de la organización
- `logo` (Active Storage attachment) - Logo de la organización
- Timestamps: `created_at`, `updated_at`

**Justificación del Diseño**:
- `dependent: :restrict_with_error` previene la eliminación accidental de organizaciones con programas
- La validación del logo asegura tipos de archivo y tamaños apropiados
- Se generarán variantes de Active Storage: thumbnail (200x200), medium (400x400), large (800x800)

#### Modelo AcademicProgram
```ruby
# app/models/academic_program.rb
class AcademicProgram < ApplicationRecord
  belongs_to :organization
  has_many :curriculum_plans, dependent: :restrict_with_error

  validates :name, presence: true
  validates :code, presence: true, uniqueness: true
  validates :organization, presence: true

  scope :active, -> { where(active: true) }
  scope :by_organization, ->(org_id) { where(organization_id: org_id) }
end
```

**Atributos**:
- `name` (string, requerido) - Nombre del programa
- `code` (string, requerido, único) - Código del programa
- `description` (text, opcional) - Descripción del programa
- `active` (boolean, default: true) - Estado activo
- `organization_id` (foreign key, requerido)
- Timestamps: `created_at`, `updated_at`

**Justificación del Diseño**:
- El código único asegura que no haya programas duplicados en el sistema
- El flag activo permite desactivación suave sin eliminación
- Los scopes proporcionan patrones de consulta comunes

#### Modelo CurriculumPlan
```ruby
# app/models/curriculum_plan.rb
class CurriculumPlan < ApplicationRecord
  belongs_to :academic_program
  has_many :modular_certifications, dependent: :restrict_with_error
  has_many :didactic_units, dependent: :restrict_with_error

  validates :name, presence: true
  validates :duration_years, presence: true, numericality: { greater_than: 0 }
  validates :total_credits, presence: true, numericality: { greater_than: 0 }
  validates :active_from, presence: true
  validates :active_until, presence: true
  validate :validate_date_coherence
  validate :validate_single_active_plan, if: :active?

  scope :active, -> { where(active: true) }
  scope :historical, -> { where(active: false) }
  scope :for_program, ->(program_id) { where(academic_program_id: program_id) }

  before_save :deactivate_other_plans, if: :active_changed_to_true?

  private

  def validate_date_coherence
    if active_from.present? && active_until.present? && active_from >= active_until
      errors.add(:active_until, "debe ser posterior a active_from")
    end
  end

  def validate_single_active_plan
    existing = CurriculumPlan.active
                             .where(academic_program_id: academic_program_id)
                             .where.not(id: id)
    if existing.exists?
      errors.add(:active, "solo un plan puede estar activo por programa")
    end
  end

  def active_changed_to_true?
    active? && active_changed?
  end

  def deactivate_other_plans
    CurriculumPlan.where(academic_program_id: academic_program_id)
                  .where.not(id: id)
                  .update_all(active: false)
  end
end
```

**Atributos**:
- `name` (string, requerido) - Nombre del plan
- `duration_years` (integer, requerido) - Duración en años
- `total_credits` (integer, requerido) - Créditos totales
- `active_from` (date, requerido) - Fecha de inicio de vigencia
- `active_until` (date, requerido) - Fecha de fin de vigencia
- `active` (boolean, default: false) - Estado activo
- `approved_by` (string, opcional) - Nombre del aprobador
- `approval_date` (date, opcional) - Fecha de aprobación
- `academic_program_id` (foreign key, requerido)
- Timestamps: `created_at`, `updated_at`

**Justificación del Diseño**:
- La validación de fechas asegura coherencia temporal
- La desactivación automática de otros planes mantiene la restricción de un solo plan activo
- Tanto modular_certifications como didactic_units referencian el plan para consultas más fáciles
- Los planes históricos se preservan para trazabilidad de auditoría

#### Modelo ModularCertification
```ruby
# app/models/modular_certification.rb
class ModularCertification < ApplicationRecord
  belongs_to :curriculum_plan
  has_many :didactic_units, dependent: :restrict_with_error

  validates :name, presence: true
  validates :position, presence: true, uniqueness: { scope: :curriculum_plan_id }

  default_scope { order(position: :asc) }
end
```

**Atributos**:
- `name` (string, requerido) - Nombre del módulo
- `position` (integer, requerido, único por plan) - Orden de clasificación
- `duration_hours` (integer, opcional) - Duración en horas
- `competencies` (text, opcional) - Competencias del módulo
- `curriculum_plan_id` (foreign key, requerido)
- Timestamps: `created_at`, `updated_at`

**Justificación del Diseño**:
- El ordenamiento basado en posición proporciona secuenciación flexible
- El scope por defecto asegura ordenamiento consistente
- Campos opcionales para flexibilidad en la entrada de datos

#### Modelo DidacticUnit
```ruby
# app/models/didactic_unit.rb
class DidacticUnit < ApplicationRecord
  belongs_to :modular_certification
  belongs_to :curriculum_plan

  validates :name, presence: true
  validates :code, presence: true, uniqueness: { scope: :curriculum_plan_id }
end
```

**Atributos**:
- `name` (string, requerido) - Nombre de la unidad
- `code` (string, requerido, único por plan) - Código de la unidad
- `credits` (integer, opcional) - Horas crédito
- `total_hours` (integer, opcional) - Horas totales
- `recommended_semester` (integer, opcional) - Semestre recomendado
- `learning_outcomes` (text, opcional) - Resultados de aprendizaje esperados
- `modular_certification_id` (foreign key, requerido)
- `curriculum_plan_id` (foreign key, requerido)
- Timestamps: `created_at`, `updated_at`

**Justificación del Diseño**:
- Las claves foráneas duales (módulo y plan) optimizan las consultas
- Validaciones mínimas para permitir flexibilidad en la entrada de datos
- Campos opcionales para créditos, horas y resultados de aprendizaje

### 2. Controladores

#### App::CurriculumManagement::BaseController
```ruby
# app/controllers/app/curriculum_management/base_controller.rb
module App
  module CurriculumManagement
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

**Justificación del Diseño**:
- Espacio de nombres bajo App::CurriculumManagement para organización
- Hereda de App::BaseController (área autenticada)
- Verificación de admin centralizada con excepciones de solo lectura

#### Controladores Organizations, Programs, Plans, Modules, Units
Cada controlador sigue convenciones RESTful con acciones estándar:
- `index` - Listar todos (solo lectura para no-admins)
- `show` - Mostrar detalles (solo lectura para no-admins)
- `new` - Formulario nuevo (solo admin)
- `create` - Crear registro (solo admin)
- `edit` - Formulario de edición (solo admin)
- `update` - Actualizar registro (solo admin)
- `destroy` - Eliminar registro (solo admin)

**Patrón de Diseño**: CRUD estándar de Rails con Hotwire Turbo Frames para UX fluida

### 3. Vistas y Componentes UI

#### Estructura de Layout
```
app/views/app/curriculum_management/
├── organizations/
│   ├── index.html.erb
│   ├── show.html.erb
│   ├── _form.html.erb
│   └── _organization_card.html.erb
├── academic_programs/
│   ├── index.html.erb
│   ├── show.html.erb
│   └── _form.html.erb
├── curriculum_plans/
│   ├── index.html.erb
│   ├── show.html.erb (vista jerárquica)
│   ├── _form.html.erb
│   └── _statistics.html.erb
├── modular_certifications/
│   ├── _form.html.erb
│   └── _module_card.html.erb
└── didactic_units/
    ├── _form.html.erb
    └── _unit_card.html.erb
```

**Decisiones de Diseño**:
- Usar componentes del sistema de diseño Aurora16 (cards, buttons, inputs)
- Turbo Frames para edición en línea sin recargas de página
- Controladores Stimulus para elementos interactivos (carga de logo)
- Vista de árbol jerárquico para visualización del plan de estudios

#### Componentes UI Clave

**Carga de Logo de Organización**:
- Interfaz de arrastrar y soltar usando controlador Stimulus
- Vista previa antes de cargar
- Visualización de variantes (thumbnail en listas, large en vista detallada)
- Retroalimentación de validación de archivos

**Vista Jerárquica del Plan de Estudios**:
- Estructura de árbol colapsable
- Tarjetas de módulos listando unidades didácticas
- Tarjetas de unidades con información básica
- Panel de estadísticas (total de módulos, unidades)

## Modelos de Datos

### Esquema de Base de Datos

```ruby
# db/migrate/XXXXXX_create_curriculum_management_tables.rb

create_table :organizations do |t|
  t.string :name, null: false, index: { unique: true }
  t.text :description
  t.timestamps
end

create_table :academic_programs do |t|
  t.string :name, null: false
  t.string :code, null: false, index: { unique: true }
  t.text :description
  t.boolean :active, default: true, null: false
  t.references :organization, null: false, foreign_key: true
  t.timestamps

  t.index [:organization_id, :active]
end

create_table :curriculum_plans do |t|
  t.string :name, null: false
  t.integer :duration_years, null: false
  t.integer :total_credits, null: false
  t.date :active_from, null: false
  t.date :active_until, null: false
  t.boolean :active, default: false, null: false
  t.string :approved_by
  t.date :approval_date
  t.references :academic_program, null: false, foreign_key: true
  t.timestamps

  t.index [:academic_program_id, :active]
end

create_table :modular_certifications do |t|
  t.string :name, null: false
  t.integer :position, null: false
  t.integer :duration_hours
  t.text :competencies
  t.references :curriculum_plan, null: false, foreign_key: true
  t.timestamps

  t.index [:curriculum_plan_id, :position], unique: true
end

create_table :didactic_units do |t|
  t.string :name, null: false
  t.string :code, null: false
  t.integer :credits
  t.integer :total_hours
  t.integer :recommended_semester
  t.text :learning_outcomes
  t.references :modular_certification, null: false, foreign_key: true
  t.references :curriculum_plan, null: false, foreign_key: true
  t.timestamps

  t.index [:curriculum_plan_id, :code], unique: true
  t.index :modular_certification_id
end
```

**Justificación del Diseño**:
- Índices compuestos para patrones de consulta comunes
- Restricciones de clave foránea aseguran integridad referencial
- Restricciones únicas previenen códigos/posiciones duplicados
- Timestamps para trazabilidad de auditoría

## Manejo de Errores

### Errores de Validación
- Validaciones a nivel de modelo con mensajes de error claros
- Retroalimentación de validación de formularios usando estados de error de Aurora16
- Visualización de errores en línea con Turbo Frames

### Restricciones de Eliminación
```ruby
# Cuando la eliminación falla debido a asociaciones
rescue ActiveRecord::DeleteRestrictionError => e
  flash[:error] = "No se puede eliminar: existen registros asociados"
  redirect_back fallback_location: root_path
end
```

### Errores de Carga de Archivos
- Validación de tamaño (máx 5MB)
- Validación de formato (PNG, JPG, SVG)
- Mensajes de error amigables para el usuario
- Fallback a imagen placeholder por defecto

## Estrategia de Pruebas

### Pruebas de Modelos
- Pruebas de validación para todos los modelos
- Pruebas de asociaciones
- Pruebas de scopes

### Pruebas de Controladores
- Pruebas de autorización de admin
- Pruebas de operaciones CRUD
- Pruebas de manejo de errores
- Pruebas de comportamiento de redirección

### Pruebas de Integración
- Flujo completo de creación de currículo
- Carga y visualización de logo
- Renderizado de vista jerárquica

### Pruebas de Sistema (Opcional)
- Flujo de trabajo end-to-end de gestión curricular
- Carga de logo por arrastrar y soltar

**Enfoque de Pruebas**: Enfocarse en lógica de negocio central y rutas críticas. Tareas opcionales marcadas con * en el plan de implementación.

## Consideraciones de Seguridad

### Autorización
- Operaciones de escritura solo para admin
- Acceso de lectura para usuarios autenticados
- Registro de auditoría para todas las acciones de admin

### Seguridad de Carga de Archivos
- Validación de tipo de contenido
- Límites de tamaño de archivo
- Escaneo de virus (recomendación para producción)
- Almacenamiento seguro con URLs firmadas

### Prevención de Inyección SQL
- Consultas parametrizadas (por defecto en Rails)
- Protección de parámetros fuertes para asignación masiva

### Protección CSRF
- Tokens CSRF de Rails (por defecto)
- Seguridad de Turbo frame

## Consideraciones de Rendimiento

### Optimización de Base de Datos
- Índices en claves foráneas y columnas consultadas frecuentemente
- Carga eager para consultas jerárquicas (`includes`)
- Counter caches para agregaciones (si es necesario)

### Estrategia de Caché
- Fragment caching para vistas de planes de estudio
- Russian doll caching para estructuras anidadas
- Invalidación de caché en actualizaciones

### Almacenamiento de Archivos
- CDN para entrega de logos
- Generación de variantes de imagen (trabajo en segundo plano)
- Carga lazy para imágenes

### Optimización de Consultas
```ruby
# Carga jerárquica eficiente
CurriculumPlan.includes(
  modular_certifications: :didactic_units
).find(id)
```

## Accesibilidad

- Estructura HTML semántica
- Etiquetas ARIA para elementos interactivos
- Soporte de navegación por teclado
- Amigable con lectores de pantalla
- Cumplimiento de contraste de color (sistema de diseño Aurora16)
- Indicadores de foco en todos los elementos interactivos

## Mejoras Futuras

1. **Control de Versiones**: Rastrear cambios del currículo a lo largo del tiempo
2. **Importar/Exportar**: Importación masiva desde hojas de cálculo
3. **Plantillas**: Plantillas de planes de estudio
4. **Comparación**: Comparar diferentes planes de estudio
5. **Reportes**: Análisis y reportes sobre estructura curricular
6. **Colaboración**: Edición multi-usuario con resolución de conflictos
7. **Flujo de Aprobación**: Proceso de aprobación multi-paso
8. **Integración**: Exportar a sistemas LMS

## Deuda Técnica y Compromisos

### Almacenamiento de Competencias y Resultados de Aprendizaje
**Actual**: Almacenado como texto en base de datos
**Compromiso**: Implementación simple vs. datos estructurados
**Futuro**: Tablas dedicadas con relaciones si se necesitan consultas complejas

### Variantes de Logo
**Actual**: Generadas al cargar
**Compromiso**: Espacio de almacenamiento vs. rendimiento
**Futuro**: Generación bajo demanda con caché

### Registro de Auditoría
**Actual**: Timestamps básicos
**Compromiso**: Simple vs. trazabilidad de auditoría completa
**Futuro**: Tabla de registro de auditoría dedicada con gem paper_trail
