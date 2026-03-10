# Project Structure

## Standard Rails Organization
This project follows Rails 8 conventions with some modern additions.

### Core Application Structure
```
app/
├── assets/           # Static assets (images, stylesheets)
│   └── tailwind/     # Tailwind CSS configuration
├── controllers/
│   ├── admin/        # Admin namespace controllers
│   │   ├── curriculum_management/  # Curriculum CRUD
│   │   │   ├── organizations_controller.rb
│   │   │   ├── academic_programs_controller.rb
│   │   │   ├── curriculum_plans_controller.rb
│   │   │   ├── modular_certifications_controller.rb
│   │   │   └── didactic_units_controller.rb
│   │   ├── term_delivery/          # Academic periods & offerings
│   │   │   ├── academic_periods_controller.rb
│   │   │   └── course_offerings_controller.rb
│   │   ├── base_controller.rb
│   │   ├── dashboard_controller.rb
│   │   ├── users_controller.rb
│   │   └── payments_controller.rb
│   ├── app/          # User-facing controllers (docentes)
│   │   ├── base_controller.rb
│   │   ├── dashboard_controller.rb
│   │   ├── courses_controller.rb (Teaching Assignments)
│   │   ├── syllabus_controller.rb
│   │   └── academic_programs_controller.rb
│   ├── users/        # Devise/OmniAuth callbacks
│   │   └── omniauth_callbacks_controller.rb
│   ├── application_controller.rb
│   ├── design_system_controller.rb
│   ├── pages_controller.rb (High Voltage)
│   └── academic_programs_controller.rb (public profiles)
├── helpers/          # View helper methods
│   └── design_system_helper.rb
├── javascript/       # Stimulus controllers and JS modules
│   └── controllers/
├── jobs/            # Background job classes
├── mailers/         # Email handling
├── models/          # Data models (11 modelos principales)
│   ├── organization.rb
│   ├── academic_program.rb
│   ├── curriculum_plan.rb
│   ├── modular_certification.rb
│   ├── didactic_unit.rb
│   ├── academic_period.rb
│   ├── course_offering.rb
│   ├── teaching_assignment.rb
│   ├── user.rb
│   ├── payment.rb
│   ├── syllabus.rb
│   ├── syllabus_section.rb
│   └── syllabus_week.rb
├── services/        # Business logic services
│   └── (servicios según necesidad)
└── views/           # Templates and layouts
    ├── admin/       # Admin views
    │   ├── curriculum_management/
    │   ├── term_delivery/
    │   ├── users/
    │   └── payments/
    ├── app/         # User views
    │   ├── dashboard/
    │   ├── courses/
    │   └── syllabus/
    ├── components/  # Reusable UI components
    ├── design_system/  # Design system docs
    └── pages/       # High Voltage static pages
```

### Configuration & Environment
```
config/
├── environments/    # Environment-specific settings
├── initializers/    # App initialization code
├── locales/         # i18n files (solo es.yml - NO generar en.yml)
├── application.rb   # Main app config (locale: es, timezone: Lima)
├── database.yml     # Multi-database configuration
├── deploy.yml       # Kamal deployment config
└── routes.rb        # URL routing
```

### Database & Migrations
```
db/
├── schema.rb        # Primary database schema
├── cable_schema.rb  # Cable database schema
├── cache_schema.rb  # Cache database schema
├── queue_schema.rb  # Queue database schema
└── seeds.rb         # Sample data
```

## Key Conventions

### Multi-Database Setup
- **Primary**: Main application data
- **Queue**: Solid Queue job storage
- **Cable**: WebSocket connection data
- **Cache**: Solid Cache storage (production only)

### Namespaced Controllers
- `Admin::` - Requires admin role, curriculum/term management, users & payments
  - `Admin::CurriculumManagement::` - Organizations, Programs, Plans, Certifications, Units
  - `Admin::TermDelivery::` - Academic Periods, Course Offerings
- `App::` - Authenticated users (docentes), course management & syllabus
- `Users::` - Devise OmniAuth callbacks

### Routes Structure
```ruby
# Public routes
resources :academic_programs, only: [:show], path: "programas"  # Public profiles
get "/terms", to: "high_voltage/pages#show", id: "terms"
get "/privacy", to: "high_voltage/pages#show", id: "privacy"

# Design system
get "design-system", to: "design_system#index"
get "design-system/buttons", to: "design_system#buttons"
get "design-system/inputs", to: "design_system#inputs"
get "design-system/cards", to: "design_system#cards"
get "design-system/modals", to: "design_system#modals"
get "design-system/typography", to: "design_system#typography"
get "design-system/components", to: "design_system#components"

# Admin namespace
namespace :admin do
  root to: "dashboard#index"

  resources :users, only: [:index, :show, :edit, :update] do
    resources :payments
  end

  namespace :curriculum_management do
    resources :organizations
    resources :academic_programs
    resources :curriculum_plans do
      resources :modular_certifications, except: [:index, :show] do
        member do
          get :import_units
          post :process_import
        end
      end
    end
    resources :modular_certifications, only: [] do
      resources :didactic_units, except: [:index, :show]
    end
  end

  namespace :term_delivery do
    resources :organizations, only: [] do
      resources :academic_periods
    end
    resources :academic_periods, only: [] do
      resources :course_offerings
    end
  end
end

# App namespace (docentes)
namespace :app do
  root to: "dashboard#index"

  resources :academic_programs, only: [:show]

  resources :courses, only: [:index, :show, :new, :create, :destroy] do
    collection do
      post :set_wizard_step
    end
    member do
      patch :mark_as_finished
    end

    # Syllabus (singular resource)
    resource :syllabus, only: [:show, :new, :create] do
      post :regenerate
      post :finalize
      get :download_document
      patch "sections/:id", to: "syllabus#update_section"
      post "sections/:id/regenerate", to: "syllabus#regenerate_section"
      patch :update_instructor_info
    end
  end
end

# Authenticated root
authenticated :user do
  root to: "app/dashboard#index", as: :authenticated_root
end

# Mission Control Jobs
mount MissionControl::Jobs::Engine, at: "/jobs"

# Letter Opener Web (development only)
mount LetterOpenerWeb::Engine, at: "/letter_opener" if Rails.env.development?
```

### JavaScript Organization
- Use Stimulus controllers in `app/javascript/controllers/`
- Import maps defined in `config/importmap.rb`
- Follow Rails UJS patterns with Turbo

### Asset Pipeline
- Propshaft handles asset compilation
- Place images in `app/assets/images/`
- CSS in `app/assets/tailwind/` (Tailwind CSS)
- Design tokens defined in `config/design_tokens.rb`

### Static Pages
- High Voltage for static pages (`/terms`, `/privacy`)
- Pages in `app/views/pages/`

### Environment Variables
- Use `.env` for local development (gitignored)
- Production secrets managed via Kamal secrets
- Database credentials via ENV vars

## Características Especiales de los Modelos

### JSONB Fields
- **Academic Program**: `specific_competencies`, `employability_competencies`, `performance_scopes` (arrays, default: [])
- **Didactic Unit**: `indicators` (array de objetos con description y contents, default: [])

### Active Storage
- **Organization**: `logo` attachment (PNG, JPG, JPEG, SVG, max 5MB), `syllabus_template` attachment (.docx, max 10MB)
- **Syllabus**: `generated_document` attachment

### Enums
- **Didactic Unit**: `capacity_type` (technical, employability, default: technical)
- **Academic Period**: `status` (planned, active, finished, default: planned)
- **Course Offering**: `modality` (in_person, virtual, hybrid, default: in_person)
- **Syllabus**: `status` (pending, generating, completed, failed), `review_status` (draft, finalized)
- **Syllabus Section**: `section_type` (10 tipos), `status` (pending, generating, completed, error)
- **Syllabus Week**: `week_type` (regular, recovery_process, recovery_evaluation)

### Scopes Importantes
- **Organization**: `active`
- **Academic Program**: `active`, `by_organization`
- **Curriculum Plan**: `active`, `historical`, `for_program`
- **Academic Period**: `by_organization`, `active_periods`, `recent_first`
- **Course Offering**: `for_period`
- **Teaching Assignment**: `for_user`, `for_period`, `active`, `finished`
- **Syllabus Week**: `ordered`, `regular_weeks`, `recovery_weeks`
- **Syllabus Section**: `ordered`
- **Payment**: `recent`, `by_year`
- **User**: `admins`, `non_admins`

### Validaciones Clave
- **Curriculum Plan**: `active_until` debe ser posterior a `active_from`
- **Academic Period**: `end_date` debe ser posterior a `start_date`
- **Course Offering**: `section_code` único por período y unidad didáctica, `capacity` numericality > 0 (allow_nil)
- **Teaching Assignment**:
  - No duplicar asignaciones activas para la misma oferta (unique index where finished = false)
  - Solo períodos activos (on create)
  - `work_email` formato válido (allow_blank)
- **Syllabus**: `teaching_assignment_id` único (1:1 relationship)
- **Syllabus Week**: `week_number` único por sílabo (1-18)
- **Payment**: `payment_method` inclusion in PAYMENT_METHODS

### Delegations
- **Course Offering**: `organization`, `curriculum_plan`, `modular_certification` (via didactic_unit)
- **Teaching Assignment**: `organization`, `didactic_unit`, `academic_period` (via course_offering)
- **Syllabus**: `didactic_unit`, `course_offering`, `academic_period`, `user`, `organization`

### Callbacks
- **Didactic Unit**: `before_save :calculate_totals` (suma créditos y horas)

### Default Scopes
- **Modular Certification**: `order(position: :asc)`

### Métodos Helper Importantes
- **User**: `full_name`, `display_name`, `can_create_more_courses?`, `remaining_course_slots`, `access_expires_soon?`, `access_expired?`, `from_omniauth(auth)`
- **Teaching Assignment**: `active?`, `finished?`, `display_name`, `display_shift`, `display_formal_name`, `display_work_email`, `mark_as_finished!`
- **Course Offering**: `full_code`, `teachers_count`, `teachers`
- **Syllabus**: `editable?`, `finalize!`, `current_week_number`, `to_document_data`
- **Payment**: `formatted_amount`
- **Didactic Unit**: `indicators_attributes=(attributes)`

### Code Style
- Follow RuboCop Rails Omakase rules
- Use Rails conventions for naming and structure
- Security scanning with Brakeman
