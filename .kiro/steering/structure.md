# Project Structure

## Standard Rails Organization
This project follows Rails 8 conventions with some modern additions.

### Core Application Structure
```
app/
├── assets/           # Static assets (images, stylesheets)
├── controllers/
│   ├── admin/        # Admin namespace controllers
│   │   ├── curriculum_management/  # Curriculum CRUD
│   │   └── term_delivery/          # Academic periods & offerings
│   ├── app/          # User-facing controllers
│   │   ├── dashboard_controller.rb
│   │   └── courses_controller.rb
│   └── users/        # Devise/OmniAuth callbacks
├── helpers/          # View helper methods
├── javascript/       # Stimulus controllers and JS modules
├── jobs/            # Background job classes
├── mailers/         # Email handling
├── models/          # Data models
│   ├── organization.rb
│   ├── academic_program.rb
│   ├── curriculum_plan.rb
│   ├── modular_certification.rb
│   ├── didactic_unit.rb
│   ├── academic_period.rb
│   ├── course_offering.rb
│   ├── teaching_assignment.rb
│   └── user.rb
├── services/        # Business logic services
│   ├── course_service.rb
│   └── term_delivery/
└── views/           # Templates and layouts
    ├── admin/       # Admin views
    ├── app/         # User views
    ├── components/  # Reusable UI components
    └── design_system/  # Design system docs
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
- `Admin::` - Requires admin role, curriculum/term management
- `App::` - Authenticated users, course management
- `Users::` - Devise OmniAuth callbacks

### Routes Structure
```ruby
# Admin namespace
namespace :admin do
  namespace :curriculum_management do
    resources :organizations, :academic_programs, :curriculum_plans
    # nested: modular_certifications, didactic_units
  end
  namespace :term_delivery do
    # nested: academic_periods, course_offerings
  end
end

# App namespace (users)
namespace :app do
  resources :courses
end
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

### Code Style
- Follow RuboCop Rails Omakase rules
- Use Rails conventions for naming and structure
- Security scanning with Brakeman
