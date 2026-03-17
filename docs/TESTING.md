# Guía de Testing - Aurora16

Esta guía documenta cómo usar el framework de testing RSpec en Aurora16 para escribir y ejecutar pruebas automatizadas.

## Ejecutar Specs

### Ejecutar todos los specs
```bash
bundle exec rspec
```

### Ejecutar specs por tipo
```bash
bundle exec rspec spec/models          # Solo model specs
bundle exec rspec spec/requests        # Solo request specs
bundle exec rspec spec/services        # Solo service specs
bundle exec rspec spec/jobs            # Solo job specs
```

### Ejecutar un archivo específico
```bash
bundle exec rspec spec/models/user_spec.rb
```

### Ejecutar un ejemplo específico por línea
```bash
bundle exec rspec spec/models/user_spec.rb:25
```

### Opciones útiles
```bash
# Formato de documentación (más legible)
bundle exec rspec --format documentation

# Solo ejecutar specs que fallaron la última vez
bundle exec rspec --only-failures

# Ejecutar en orden aleatorio (detectar dependencias)
bundle exec rspec --order random

# Ver specs más lentos
bundle exec rspec --profile
```

## Estructura Básica de Specs

### Model Specs

Los model specs prueban validaciones, asociaciones, scopes y métodos de instancia/clase.

**Ubicación**: `spec/models/`

**Ejemplo - User Model** (`spec/models/user_spec.rb`):
```ruby
require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:email) }
    it { should validate_numericality_of(:active_courses_limit).is_greater_than(0).only_integer }
  end

  describe 'associations' do
    it { should have_many(:teaching_assignments).dependent(:destroy) }
    it { should have_many(:payments).dependent(:destroy) }
    it { should belong_to(:last_active_course).class_name('TeachingAssignment').optional }
  end

  describe '#full_name' do
    context 'when both first_name and last_name are present' do
      it 'returns first and last name concatenated' do
        user = create(:user, first_name: 'John', last_name: 'Doe')
        expect(user.full_name).to eq('John Doe')
      end
    end

    context 'when only first_name is present' do
      it 'returns only first_name' do
        user = create(:user, first_name: 'John', last_name: nil)
        expect(user.full_name).to eq('John')
      end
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

**Ejemplo - Organization Model** (`spec/models/organization_spec.rb`):
```ruby
require 'rails_helper'

RSpec.describe Organization, type: :model do
  subject { build(:organization) }

  describe 'validations' do
    it { should validate_presence_of(:name) }
    it { should validate_uniqueness_of(:name) }
  end

  describe 'associations' do
    it { should have_many(:academic_programs).dependent(:restrict_with_error) }
    it { should have_many(:academic_periods).dependent(:restrict_with_error) }
  end

  describe 'scopes' do
    describe '.active' do
      it 'returns only active organizations' do
        active_org = create(:organization, active: true)
        inactive_org = create(:organization, :inactive)

        expect(Organization.active).to include(active_org)
        expect(Organization.active).not_to include(inactive_org)
      end
    end
  end
end
```

### Request Specs

Los request specs prueban endpoints HTTP, respuestas, autenticación y autorización.

**Ubicación**: `spec/requests/`

**Ejemplo - App::Courses** (`spec/requests/app/courses_spec.rb`):
```ruby
require 'rails_helper'

RSpec.describe 'App::Courses', type: :request do
  let(:user) { create(:user) }
  let(:organization) { create(:organization) }
  let(:academic_program) { create(:academic_program, organization: organization) }
  let(:curriculum_plan) { create(:curriculum_plan, academic_program: academic_program) }
  let(:didactic_unit) { create(:didactic_unit, curriculum_plan: curriculum_plan) }
  let(:academic_period) { create(:academic_period, organization: organization, status: :active) }
  let(:course_offering) { create(:course_offering, academic_period: academic_period, didactic_unit: didactic_unit) }

  describe 'GET /app/courses' do
    context 'when user is authenticated' do
      before do
        sign_in user, scope: :user
      end

      it 'returns success response' do
        get app_courses_path
        expect(response).to have_http_status(:success)
      end

      it 'displays courses page' do
        get app_courses_path
        expect(response.body).to include('Mis Cursos')
      end
    end

    context 'when user is not authenticated' do
      it 'redirects to sign in' do
        get app_courses_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end
  end

  describe 'GET /app/courses/new' do
    before do
      sign_in user, scope: :user
    end

    it 'returns success response' do
      get new_app_course_path
      expect(response).to have_http_status(:success)
    end

    context 'when user is at course limit' do
      let(:user_at_limit) { create(:user, active_courses_limit: 1) }

      before do
        sign_in user_at_limit, scope: :user
        create(:teaching_assignment, user: user_at_limit, course_offering: course_offering, finished: false)
      end

      it 'redirects to courses index' do
        get new_app_course_path
        expect(response).to redirect_to(app_courses_path)
      end
    end
  end

  describe 'DELETE /app/courses/:id' do
    let!(:teaching_assignment) { create(:teaching_assignment, user: user, course_offering: course_offering) }

    before do
      sign_in user, scope: :user
    end

    it 'deletes the teaching assignment' do
      expect {
        delete app_course_path(teaching_assignment)
      }.to change(TeachingAssignment, :count).by(-1)
    end

    it 'redirects to courses index' do
      delete app_course_path(teaching_assignment)
      expect(response).to redirect_to(app_courses_path)
    end
  end
end
```

### Service Specs

Los service specs prueban la lógica de negocio en clases de servicio.

**Ubicación**: `spec/services/`

**Ejemplo básico**:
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

### Job Specs

Los job specs prueban trabajos en segundo plano.

**Ubicación**: `spec/jobs/`

**Ejemplo básico**:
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

## Usar Factories (FactoryBot)

FactoryBot permite crear datos de prueba de forma programática.

### Crear registros

```ruby
# Crear y guardar en la base de datos
user = create(:user)

# Crear con atributos personalizados
user = create(:user, first_name: 'Jane', last_name: 'Smith')

# Crear con trait
admin = create(:user, :admin)
user_at_limit = create(:user, :at_limit)

# Construir sin guardar (más rápido)
user = build(:user)

# Crear múltiples registros
users = create_list(:user, 3)
```

### Factories disponibles

Las factories están definidas en `spec/factories/`:

**users.rb** - Usuarios
```ruby
user = create(:user)  # Usuario básico
admin = create(:user, :admin)  # Usuario administrador
user_at_limit = create(:user, :at_limit)  # Usuario con límite de 1 curso
```

**organizations.rb** - Organizaciones
```ruby
org = create(:organization)  # Organización activa
inactive_org = create(:organization, :inactive)  # Organización inactiva
```

**academic_programs.rb** - Programas académicos
```ruby
program = create(:academic_program, organization: organization)
```

**curriculum_plans.rb** - Planes curriculares
```ruby
plan = create(:curriculum_plan, academic_program: academic_program)
```

**modular_certifications.rb** - Certificaciones modulares
```ruby
certification = create(:modular_certification, curriculum_plan: curriculum_plan)
```

**didactic_units.rb** - Unidades didácticas
```ruby
unit = create(:didactic_unit,
  modular_certification: certification,
  curriculum_plan: curriculum_plan
)
```

**academic_periods.rb** - Períodos académicos
```ruby
period = create(:academic_period, organization: organization)
planned_period = create(:academic_period, :planned)
finished_period = create(:academic_period, :finished)
```

**course_offerings.rb** - Ofertas de curso
```ruby
offering = create(:course_offering,
  academic_period: academic_period,
  didactic_unit: didactic_unit
)
```

**teaching_assignments.rb** - Asignaciones docentes
```ruby
assignment = create(:teaching_assignment,
  user: user,
  course_offering: course_offering
)
finished_assignment = create(:teaching_assignment, :finished)
```

## Patrones Comunes

### Testing con Devise

```ruby
# En request specs - autenticar usuario (IMPORTANTE: usar scope: :user)
before do
  sign_in user, scope: :user
end

# Verificar redirección a login
expect(response).to redirect_to(new_user_session_path)
```

### Mocking de Servicios Externos

```ruby
# Mock de llamadas a LLM
allow_any_instance_of(SyllabusServices::LlmClient)
  .to receive(:generate_section).and_return('Contenido generado')

# Mock de métodos de clase
allow(User).to receive(:from_omniauth).and_return(user)

# Mock de Active Storage
allow_any_instance_of(ActiveStorage::Blob)
  .to receive(:upload).and_return(true)
```

### Testing de Background Jobs

```ruby
# Verificar que un job fue encolado
expect {
  service.generate
}.to have_enqueued_job(SyllabusGenerationJob)

# Verificar con argumentos específicos
expect {
  service.generate
}.to have_enqueued_job(SyllabusGenerationJob).with(syllabus.id)

# Ejecutar jobs encolados inmediatamente
perform_enqueued_jobs do
  SyllabusGenerationJob.perform_later(syllabus.id)
end
```

### Testing de Cambios en Base de Datos

```ruby
# Verificar que se crea un registro
expect {
  post app_courses_path, params: valid_params
}.to change(TeachingAssignment, :count).by(1)

# Verificar que se elimina un registro
expect {
  delete app_course_path(teaching_assignment)
}.to change(TeachingAssignment, :count).by(-1)

# Verificar que no cambia
expect {
  post app_courses_path, params: invalid_params
}.not_to change(TeachingAssignment, :count)
```

### Testing de Validaciones con Shoulda Matchers

```ruby
# Validaciones de presencia
it { should validate_presence_of(:name) }

# Validaciones de unicidad
it { should validate_uniqueness_of(:email).case_insensitive }

# Validaciones numéricas
it { should validate_numericality_of(:active_courses_limit).is_greater_than(0) }

# Asociaciones
it { should belong_to(:organization) }
it { should have_many(:academic_programs) }
it { should have_one(:syllabus) }
```

### Uso de let y let!

```ruby
# let: lazy loading (se crea cuando se usa)
let(:user) { create(:user) }

# let!: eager loading (se crea antes de cada test)
let!(:user) { create(:user) }

# Útil para setup que necesitas en todos los tests
let!(:organization) { create(:organization) }
let!(:academic_program) { create(:academic_program, organization: organization) }
```

### Contexts para Organizar Tests

```ruby
describe '#can_create_more_courses?' do
  context 'when user is under limit' do
    it 'returns true' do
      # test code
    end
  end

  context 'when user is at limit' do
    it 'returns false' do
      # test code
    end
  end

  context 'when user has no active courses' do
    it 'returns true' do
      # test code
    end
  end
end
```

## Matchers Útiles

### Matchers de RSpec

```ruby
# Igualdad
expect(user.full_name).to eq('John Doe')

# Verdadero/Falso
expect(user.admin?).to be true
expect(user.admin?).to be_truthy
expect(user.admin?).to be_falsey

# Nil
expect(user.last_active_course).to be_nil

# Inclusión
expect([1, 2, 3]).to include(2)

# Tipo
expect(user).to be_a(User)

# Excepciones
expect { user.save! }.to raise_error(ActiveRecord::RecordInvalid)
```

### Matchers de Request Specs

```ruby
# Status HTTP
expect(response).to have_http_status(:success)
expect(response).to have_http_status(200)
expect(response).to have_http_status(:not_found)

# Redirecciones
expect(response).to redirect_to(app_courses_path)

# Contenido
expect(response.body).to include('Welcome')
```

## Configuración de Base de Datos de Test

La base de datos de test se configura automáticamente, pero puedes recrearla si es necesario:

```bash
# Crear base de datos de test
bundle exec rails db:create RAILS_ENV=test

# Cargar schema
bundle exec rails db:schema:load RAILS_ENV=test

# Migrar base de datos de test
bundle exec rails db:migrate RAILS_ENV=test

# Limpiar y recargar
bundle exec rails db:test:prepare
```

## Debugging de Tests

### Usar binding.pry

Agrega `binding.pry` en tu spec para pausar la ejecución:

```ruby
it 'does something' do
  user = create(:user)
  binding.pry  # La ejecución se pausa aquí
  expect(user.full_name).to eq('John Doe')
end
```

### Ver output con puts

```ruby
it 'does something' do
  user = create(:user)
  puts user.inspect
  puts user.attributes
  expect(user.full_name).to eq('John Doe')
end
```

### Ejecutar un solo test

```bash
# Por línea
bundle exec rspec spec/models/user_spec.rb:25

# Por descripción (aproximada)
bundle exec rspec spec/models/user_spec.rb -e "full_name"
```

## Mejores Prácticas

1. **Un concepto por test**: Cada `it` debe probar una sola cosa
2. **Nombres descriptivos**: Usa descripciones claras de lo que se está probando
3. **Arrange-Act-Assert**: Organiza tu test en setup, ejecución y verificación
4. **Usar factories**: Prefiere factories sobre crear registros manualmente
5. **Mockear servicios externos**: Siempre mockea llamadas a APIs, LLM, S3, etc.
6. **Tests independientes**: Cada test debe poder ejecutarse solo
7. **Evitar lógica compleja**: Los tests deben ser simples y directos
8. **Usar contexts**: Agrupa tests relacionados con `context`
9. **DRY con let**: Usa `let` para compartir setup entre tests
10. **Tests rápidos**: Usa `build` en lugar de `create` cuando no necesites persistencia

## Recursos Adicionales

- [RSpec Rails Documentation](https://rspec.info/documentation/latest/rspec-rails/)
- [FactoryBot Getting Started](https://github.com/thoughtbot/factory_bot/blob/master/GETTING_STARTED.md)
- [Shoulda Matchers](https://github.com/thoughtbot/shoulda-matchers)
- [Better Specs](https://www.betterspecs.org/) - Mejores prácticas de RSpec
- [Testing Rails Applications Guide](https://guides.rubyonrails.org/testing.html)
