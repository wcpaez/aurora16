# Design Document

## Overview

Este documento describe el diseño técnico para integrar un framework de testing automatizado en Aurora16. La solución se basa en **RSpec** complementado con herramientas modernas del ecosistema Rails para mejorar la experiencia de desarrollo. El diseño prioriza expresividad, enfoque BDD (Behavior-Driven Development), y facilidad de mantenimiento a largo plazo.

### Design Decisions

**¿Por qué RSpec en lugar de Minitest?**
- Sintaxis más expresiva y orientada a BDD, facilitando la descripción de comportamiento
- Ecosistema más amplio de herramientas y mejor integración con gems modernas
- Mayor adopción en la comunidad Rails, facilitando onboarding y búsqueda de soluciones
- Tests que sirven como documentación ejecutable del sistema
- Mejor soporte para testing asistido por IA debido a su sintaxis declarativa
- Ver [ADR-001](./adr-001-testing-framework-selection.md) para detalles completos de la decisión

**¿Por qué no incluir E2E testing ahora?**
- El alcance se enfoca en establecer la base de testing (unit + integration)
- E2E requiere herramientas adicionales (Capybara, Selenium) que agregan complejidad
- Es mejor establecer buenos hábitos con tests más rápidos primero
- E2E puede agregarse en una fase posterior cuando la cobertura básica esté establecida

## Architecture

### Testing Stack

```
┌─────────────────────────────────────────────────────┐
│                   Test Suite                        │
├─────────────────────────────────────────────────────┤
│                                                     │
│  ┌──────────────┐         ┌──────────────────┐    │
│  │ Unit Specs   │         │ Integration Specs│    │
│  │              │         │                  │    │
│  │ - Models     │         │ - Requests       │    │
│  │ - Services   │         │ - Controllers    │    │
│  │ - Helpers    │         │ - Mailers        │    │
│  │ - Jobs       │         │ - Features       │    │
│  └──────────────┘         └──────────────────┘    │
│                                                     │
├─────────────────────────────────────────────────────┤
│              Testing Framework Layer                │
│                                                     │
│  ┌──────────────────────────────────────────────┐  │
│  │ RSpec (Core)                                 │  │
│  │ - describe/context/it DSL                    │  │
│  │ - Expectations (expect/should)               │  │
│  │ - Matchers                                   │  │
│  │ - Mocks & Stubs                              │  │
│  └──────────────────────────────────────────────┘  │
│                                                     │
│  ┌──────────────────────────────────────────────┐  │
│  │ RSpec Rails                                  │  │
│  │ - Model specs                                │  │
│  │ - Request specs                              │  │
│  │ - Controller specs (legacy)                  │  │
│  │ - Helper specs                               │  │
│  │ - Job specs                                  │  │
│  └──────────────────────────────────────────────┘  │
│                                                     │
│  ┌──────────────────────────────────────────────┐  │
│  │ Additional Tools                             │  │
│  │ - FactoryBot (test data)                     │  │
│  │ - Shoulda Matchers (Rails matchers)          │  │
│  │ - Database Cleaner (optional)                │  │
│  └──────────────────────────────────────────────┘  │
│                                                     │
└─────────────────────────────────────────────────────┘
```

### Directory Structure

```
spec/
├── spec_helper.rb                 # Configuración core de RSpec
├── rails_helper.rb                # Configuración específica de Rails
├── support/                       # Helpers y configuraciones compartidas
│   ├── factory_bot.rb
│   ├── shoulda_matchers.rb
│   ├── devise.rb
│   └── database_cleaner.rb (opcional)
├── factories/                     # Definiciones de FactoryBot
│   ├── users.rb
│   ├── organizations.rb
│   ├── teaching_assignments.rb
│   └── ...
├── models/                        # Unit specs para modelos
│   ├── user_spec.rb
│   ├── organization_spec.rb
│   ├── teaching_assignment_spec.rb
│   └── ...
├── requests/                      # Integration specs (recomendado sobre controllers)
│   ├── admin/
│   │   └── dashboard_spec.rb
│   ├── app/
│   │   ├── courses_spec.rb
│   │   └── syllabus_spec.rb
│   └── ...
├── services/                      # Unit specs para servicios
│   ├── syllabus_generator_service_spec.rb
│   └── ...
├── jobs/                          # Unit specs para jobs
│   ├── syllabus_generation_job_spec.rb
│   └── ...
├── helpers/                       # Unit specs para helpers
│   └── design_system_helper_spec.rb
├── mailers/                       # Specs para mailers
│   └── devise_mailer_spec.rb
└── features/                      # Feature specs (opcional, para flujos completos)
    └── course_creation_flow_spec.rb
```

## Components and Interfaces

### 1. RSpec Configuration Files

**spec/spec_helper.rb** - Configuración core de RSpec:
- Formatters y opciones de output
- Orden aleatorio de specs
- Sintaxis expect (moderna)
- Configuración de mocks

**spec/rails_helper.rb** - Configuración Rails-specific:
- Carga del entorno Rails en modo test
- Configuración de RSpec Rails
- Inclusión de helpers (Devise, FactoryBot, Shoulda Matchers)
- Transactional fixtures
- Inferencia automática de tipo de spec por ubicación

### 2. Support Files

**spec/support/factory_bot.rb**:
```ruby
RSpec.configure do |config|
  config.include FactoryBot::Syntax::Methods
end
```

**spec/support/shoulda_matchers.rb**:
```ruby
Shoulda::Matchers.configure do |config|
  config.integrate do |with|
    with.test_framework :rspec
    with.library :rails
  end
end
```

**spec/support/devise.rb**:
```ruby
RSpec.configure do |config|
  config.include Devise::Test::IntegrationHelpers, type: :request
  config.include Devise::Test::ControllerHelpers, type: :controller
end
```

### 3. Factory Definitions

**spec/factories/users.rb**:
```ruby
FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "user#{n}@example.com" }
    first_name { "John" }
    last_name { "Doe" }
    password { "password123" }
    admin { false }
    active_courses_limit { 3 }
    confirmed_at { 1.day.ago }

    trait :admin do
      admin { true }
    end

    trait :at_limit do
      active_courses_limit { 1 }
    end
  end
end
```


### 4. Model Specs Example

**spec/models/user_spec.rb**:
```ruby
require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:email) }
    it { should validate_uniqueness_of(:email).case_insensitive }
    it { should validate_numericality_of(:active_courses_limit).is_greater_than(0) }
  end

  describe 'associations' do
    it { should have_many(:teaching_assignments) }
    it { should have_many(:payments) }
    it { should belong_to(:last_active_course).optional }
  end

  describe '#full_name' do
    it 'returns first and last name concatenated' do
      user = create(:user, first_name: 'John', last_name: 'Doe')
      expect(user.full_name).to eq('John Doe')
    end
  end

  describe '#can_create_more_courses?' do
    context 'when under limit' do
      it 'returns true' do
        user = create(:user, active_courses_limit: 3)
        create_list(:teaching_assignment, 2, user: user)
        expect(user.can_create_more_courses?).to be true
      end
    end

    context 'when at limit' do
      it 'returns false' do
        user = create(:user, :at_limit)
        create(:teaching_assignment, user: user)
        expect(user.can_create_more_courses?).to be false
      end
    end
  end
end
```

### 5. Request Specs Example

**spec/requests/app/courses_spec.rb**:
```ruby
require 'rails_helper'

RSpec.describe 'App::Courses', type: :request do
  let(:user) { create(:user) }
  let(:course_offering) { create(:course_offering) }

  before { sign_in user }

  describe 'GET /app/courses' do
    it 'returns success response' do
      get app_courses_path
      expect(response).to have_http_status(:success)
    end

    context 'when user is not authenticated' do
      before { sign_out user }

      it 'redirects to sign in' do
        get app_courses_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end
  end

  describe 'POST /app/courses' do
    context 'with valid parameters' do
      let(:valid_params) do
        { teaching_assignment: { course_offering_id: course_offering.id } }
      end

      it 'creates a new teaching assignment' do
        expect {
          post app_courses_path, params: valid_params
        }.to change(TeachingAssignment, :count).by(1)
      end

      it 'redirects to the course page' do
        post app_courses_path, params: valid_params
        expect(response).to redirect_to(app_course_path(TeachingAssignment.last))
      end
    end
  end
end
```


### 6. Service Specs Example

**spec/services/syllabus_generator_service_spec.rb**:
```ruby
require 'rails_helper'

RSpec.describe SyllabusGeneratorService do
  let(:teaching_assignment) { create(:teaching_assignment) }
  let(:service) { described_class.new(teaching_assignment) }

  describe '#generate' do
    it 'creates syllabus with correct attributes' do
      syllabus = service.generate(
        start_date: Date.today,
        academic_approach: 'Enfoque práctico'
      )

      expect(syllabus).to be_persisted
      expect(syllabus.status).to eq('pending')
      expect(syllabus.teaching_assignment).to eq(teaching_assignment)
    end

    it 'enqueues background job for generation' do
      expect {
        service.generate(start_date: Date.today)
      }.to have_enqueued_job(SyllabusGenerationJob)
    end
  end
end
```

### 7. Job Specs Example

**spec/jobs/syllabus_generation_job_spec.rb**:
```ruby
require 'rails_helper'

RSpec.describe SyllabusGenerationJob, type: :job do
  let(:syllabus) { create(:syllabus, status: :pending) }

  describe '#perform' do
    before do
      allow_any_instance_of(SyllabusServices::LlmClient)
        .to receive(:generate_section).and_return('Generated content')
    end

    it 'updates syllabus status to completed' do
      described_class.perform_now(syllabus.id)
      expect(syllabus.reload.status).to eq('completed')
    end

    context 'when an error occurs' do
      before do
        allow_any_instance_of(SyllabusServices::LlmClient)
          .to receive(:generate_section).and_raise(StandardError)
      end

      it 'updates syllabus status to failed' do
        described_class.perform_now(syllabus.id)
        expect(syllabus.reload.status).to eq('failed')
      end
    end
  end
end
```

## Data Models

### FactoryBot Strategy

FactoryBot se usa para crear datos de prueba de forma programática. Ventajas sobre fixtures:
- Más flexible y expresivo
- Mejor para relaciones complejas
- Traits para variaciones
- Secuencias para valores únicos
- Callbacks para lógica personalizada

### Factory Organization

Las factories se organizan por modelo en `spec/factories/`:
- `users.rb` - Usuarios con traits para admin, at_limit, etc.
- `organizations.rb` - Organizaciones activas/inactivas
- `academic_programs.rb` - Programas académicos
- `teaching_assignments.rb` - Asignaciones con relaciones completas
- `syllabuses.rb` - Sílabos en diferentes estados


## Error Handling

### Test Isolation

- Cada spec debe ser independiente
- Usar `let` y `let!` para setup
- Transacciones automáticas de base de datos
- Orden aleatorio para detectar dependencias

### Mocking External Services

```ruby
# Mock LLM calls
allow_any_instance_of(SyllabusServices::LlmClient)
  .to receive(:generate_section).and_return('Mocked content')

# Mock S3 uploads
allow_any_instance_of(ActiveStorage::Blob)
  .to receive(:upload).and_return(true)

# Mock external API calls
stub_request(:post, "https://api.example.com/endpoint")
  .to_return(status: 200, body: '{"status": "ok"}')
```

### Handling Async Jobs

```ruby
# Test job was enqueued
expect {
  service.generate
}.to have_enqueued_job(SyllabusGenerationJob)

# Test job execution
perform_enqueued_jobs do
  SyllabusGenerationJob.perform_later(syllabus.id)
end
```

## Testing Strategy

### Coverage Goals (Fase Inicial)

**Priority 1 - Modelos críticos**:
- User (autenticación, límites, permisos)
- TeachingAssignment (lógica de asignación)
- Syllabus (estados, validaciones)
- Organization, AcademicProgram (validaciones básicas)

**Priority 2 - Controladores principales**:
- App::CoursesController (flujo de creación)
- App::SyllabusController (generación y edición)
- Admin::DashboardController (acceso admin)

**Priority 3 - Servicios clave**:
- SyllabusGeneratorService
- CourseService (si existe lógica compleja)

**Priority 4 - Jobs críticos**:
- SyllabusGenerationJob
- SectionRegenerationJob

### Test Execution Commands

```bash
# Ejecutar todos los specs
bundle exec rspec

# Ejecutar specs de un directorio específico
bundle exec rspec spec/models
bundle exec rspec spec/requests

# Ejecutar un archivo específico
bundle exec rspec spec/models/user_spec.rb

# Ejecutar un spec específico por línea
bundle exec rspec spec/models/user_spec.rb:25

# Ejecutar con formato de documentación
bundle exec rspec --format documentation

# Ejecutar solo specs que fallaron la última vez
bundle exec rspec --only-failures

# Ejecutar specs en orden aleatorio
bundle exec rspec --order random
```

### CI/CD Integration

```yaml
# Ejemplo para GitHub Actions
test:
  runs-on: ubuntu-latest
  steps:
    - uses: actions/checkout@v2
    - name: Setup Ruby
      uses: ruby/setup-ruby@v1
      with:
        ruby-version: 3.4.7
        bundler-cache: true
    - name: Setup Database
      run: |
        bundle exec rails db:create RAILS_ENV=test
        bundle exec rails db:schema:load RAILS_ENV=test
    - name: Run specs
      run: bundle exec rspec
```


## Dependencies

### Gemfile Additions

```ruby
group :development, :test do
  # Testing framework
  gem 'rspec-rails', '~> 6.1'

  # Test data generation
  gem 'factory_bot_rails', '~> 6.4'

  # Faker for realistic test data (optional)
  gem 'faker', '~> 3.2'
end

group :test do
  # Rails-specific matchers
  gem 'shoulda-matchers', '~> 6.0'

  # Code coverage (optional)
  gem 'simplecov', require: false

  # Database cleaner (optional, for complex scenarios)
  gem 'database_cleaner-active_record', '~> 2.1'
end
```

### Rails Generator Configuration

**config/application.rb**:
```ruby
config.generators do |g|
  g.test_framework :rspec,
    fixtures: false,
    view_specs: false,
    helper_specs: false,
    routing_specs: false,
    request_specs: true,
    controller_specs: false
end
```

### Database Configuration

**config/database.yml** - Verificar configuración de test:
```yaml
test:
  <<: *default
  database: aurora16_test
```

## Documentation Structure

### Testing Guide (docs/TESTING.md)

```markdown
# Testing Guide

## Running Specs

### Run all specs
```bash
bundle exec rspec
```

### Run specific spec types
```bash
bundle exec rspec spec/models          # Model specs only
bundle exec rspec spec/requests        # Request specs only
bundle exec rspec spec/services        # Service specs only
```

### Run a specific spec file
```bash
bundle exec rspec spec/models/user_spec.rb
```

### Run a specific example
```bash
bundle exec rspec spec/models/user_spec.rb:25
```

## Writing Specs

### Model Specs

Model specs test validations, associations, scopes, and methods.

Example:
```ruby
require 'rails_helper'

RSpec.describe User, type: :model do
  describe '#full_name' do
    it 'returns first and last name' do
      user = create(:user, first_name: 'John', last_name: 'Doe')
      expect(user.full_name).to eq('John Doe')
    end
  end
end
```

### Request Specs

Request specs test HTTP endpoints, responses, and authorization.

Example:
```ruby
require 'rails_helper'

RSpec.describe 'App::Courses', type: :request do
  let(:user) { create(:user) }

  before { sign_in user }

  describe 'GET /app/courses' do
    it 'returns success' do
      get app_courses_path
      expect(response).to have_http_status(:success)
    end
  end
end
```

### Using Factories

```ruby
# Create a user
user = create(:user)

# Create with attributes
user = create(:user, first_name: 'Jane')

# Create with trait
admin = create(:user, :admin)

# Build without saving
user = build(:user)

# Create multiple
users = create_list(:user, 3)
```

## Common Patterns

### Testing with Devise

```ruby
# In request specs
before { sign_in user }

# Sign out
sign_out user
```

### Mocking External Services

```ruby
# Mock method calls
allow_any_instance_of(SyllabusServices::LlmClient)
  .to receive(:generate_section).and_return('Generated content')

# Stub class methods
allow(User).to receive(:from_omniauth).and_return(user)
```

### Testing Background Jobs

```ruby
# Test job was enqueued
expect {
  service.generate
}.to have_enqueued_job(SyllabusGenerationJob)

# Test job execution
perform_enqueued_jobs do
  SyllabusGenerationJob.perform_later(syllabus.id)
end
```
```


## Implementation Phases

### Phase 1: Setup (Foundation)
1. Add RSpec and related gems to Gemfile
2. Run `rails generate rspec:install` to create configuration files
3. Configure Rails generators for RSpec
4. Create support files (factory_bot, shoulda_matchers, devise)
5. Verify test database configuration

### Phase 2: Example Specs (Validation)
1. Create 2 model specs (User, Organization)
2. Create 1 request spec (App::Courses)
3. Create 1 service spec (if applicable)
4. Create factories for core models
5. Verify all specs pass with `bundle exec rspec`

### Phase 3: Documentation
1. Create docs/TESTING.md with comprehensive guide
2. Document common patterns and examples
3. Add CI/CD integration notes
4. Update README with testing section

### Phase 4: Expansion (Future)
- Add more model specs for critical models
- Add more request specs for main controllers
- Add feature specs for complete user flows
- Consider code coverage tools (SimpleCov)
- Expand factory definitions

## Performance Considerations

- **Parallel execution**: RSpec soporta ejecución paralela con `parallel_tests` gem
- **Database transactions**: Rails automáticamente envuelve cada spec en una transacción
- **FactoryBot**: Usar `build` en lugar de `create` cuando no se necesita persistencia
- **Mocking**: Siempre mockear llamadas externas (LLM, S3, APIs)
- **Selective running**: Usar tags y `--only-failures` para ejecutar subsets

## Security Considerations

- No incluir credenciales reales en factories
- Usar datos de prueba ficticios (Faker puede ayudar)
- Mockear servicios externos para evitar llamadas reales
- Verificar que specs de autorización cubran casos de acceso no autorizado
- Probar validaciones de seguridad (SQL injection, XSS, etc.)

## Rationale for Key Decisions

1. **RSpec over Minitest**: Sintaxis más expresiva, mejor ecosistema, mayor adopción (ver ADR-001)
2. **FactoryBot over Fixtures**: Más flexible, mejor para relaciones complejas, más mantenible
3. **Request specs over Controller specs**: Recomendación oficial de RSpec Rails, tests más realistas
4. **Shoulda Matchers**: Reduce boilerplate para validaciones y asociaciones comunes
5. **No E2E initially**: Establecer base sólida primero, E2E agrega complejidad significativa
6. **SimpleCov optional**: Útil pero no crítico para fase inicial
7. **Database Cleaner optional**: Transacciones de Rails son suficientes para la mayoría de casos

## Additional Resources

- [RSpec Rails Documentation](https://rspec.info/documentation/latest/rspec-rails/)
- [FactoryBot Getting Started](https://github.com/thoughtbot/factory_bot/blob/master/GETTING_STARTED.md)
- [Shoulda Matchers](https://github.com/thoughtbot/shoulda-matchers)
- [Better Specs](https://www.betterspecs.org/) - RSpec best practices
- [Testing Rails Applications Guide](https://guides.rubyonrails.org/testing.html)
