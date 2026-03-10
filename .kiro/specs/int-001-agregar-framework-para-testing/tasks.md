# Implementation Plan

- [ ] INT-001-BOLT-001: Configurar RSpec y dependencias
  - Agregar gems de testing al Gemfile (rspec-rails, factory_bot_rails, shoulda-matchers)
  - Agregar gems opcionales (faker para datos realistas, simplecov para cobertura)
  - Ejecutar `bundle install`
  - Ejecutar `rails generate rspec:install` para crear archivos de configuración
  - _Requirements: INT-001-1.1, INT-001-1.2, INT-001-1.3_

- [ ] INT-001-BOLT-002: Configurar Rails generators para RSpec
  - Modificar `config/application.rb` para usar RSpec como framework de testing
  - Configurar generators para crear request specs en lugar de controller specs
  - Deshabilitar generación automática de view specs, helper specs, y routing specs
  - _Requirements: INT-001-1.2, INT-001-1.5_

- [ ] INT-001-BOLT-003: Crear archivos de soporte para RSpec
- [ ] 3.1 Crear configuración de FactoryBot
  - Crear `spec/support/factory_bot.rb` con configuración para incluir sintaxis de FactoryBot
  - _Requirements: INT-001-1.2_

- [ ] 3.2 Crear configuración de Shoulda Matchers
  - Crear `spec/support/shoulda_matchers.rb` con configuración para Rails
  - _Requirements: INT-001-1.2_

- [ ] 3.3 Crear configuración de Devise
  - Crear `spec/support/devise.rb` con helpers para request y controller specs
  - _Requirements: INT-001-1.2_

- [ ] 3.4 Actualizar rails_helper.rb
  - Cargar archivos de soporte automáticamente
  - Configurar transactional fixtures
  - Configurar inferencia automática de tipo de spec
  - _Requirements: INT-001-1.2_

- [ ] INT-001-BOLT-004: Crear factories para modelos core
- [ ] 4.1 Crear factory para User
  - Definir factory con atributos básicos (email, first_name, last_name, password)
  - Agregar traits para :admin y :at_limit
  - Usar secuencias para email único
  - _Requirements: INT-001-1.5, INT-001-2.1_

- [ ] 4.2 Crear factory para Organization
  - Definir factory con atributos básicos (name, description, active)
  - Agregar trait para :inactive
  - _Requirements: INT-001-1.5, INT-001-2.1_

- [ ]* 4.3 Crear factories para jerarquía curricular
  - Crear factory para AcademicProgram con asociación a Organization
  - Crear factory para CurriculumPlan con asociación a AcademicProgram
  - Crear factory para DidacticUnit con asociación a CurriculumPlan
  - _Requirements: INT-001-1.5, INT-001-2.1_

- [ ]* 4.4 Crear factories para term delivery
  - Crear factory para AcademicPeriod con asociación a Organization
  - Crear factory para CourseOffering con asociaciones a AcademicPeriod y DidacticUnit
  - Crear factory para TeachingAssignment con asociaciones a User y CourseOffering
  - _Requirements: INT-001-1.5, INT-001-2.1_

- [ ] INT-001-BOLT-005: Crear model specs de ejemplo
- [ ] 5.1 Crear spec para User model
  - Escribir specs para validaciones (email presence, uniqueness, active_courses_limit)
  - Escribir specs para asociaciones (teaching_assignments, payments, last_active_course)
  - Escribir specs para métodos #full_name, #display_name
  - Escribir specs para métodos #can_create_more_courses?, #remaining_course_slots
  - _Requirements: INT-001-2.1, INT-001-2.3_

- [ ]* 5.2 Crear spec para método .from_omniauth
  - Escribir specs para creación de usuario desde OAuth
  - Verificar que skip confirmation para usuarios OAuth
  - _Requirements: INT-001-2.1, INT-001-2.3_

- [ ] 5.3 Crear spec para Organization model
  - Escribir specs para validaciones (name presence, uniqueness)
  - Escribir specs para asociaciones (academic_programs, academic_periods)
  - Escribir specs para scope :active
  - _Requirements: INT-001-2.1, INT-001-2.3_

- [ ] INT-001-BOLT-006: Crear request spec de ejemplo
- [ ] 6.1 Crear spec para App::Courses requests
  - Escribir spec para GET /app/courses (success response, authentication required)
  - Escribir spec para POST /app/courses con parámetros válidos (crea assignment, redirect)
  - Escribir spec para POST /app/courses cuando usuario está en límite (no crea, muestra error)
  - _Requirements: INT-001-2.2, INT-001-2.3_

- [ ]* 6.2 Agregar specs adicionales para DELETE
  - Escribir spec para DELETE /app/courses/:id (destruye assignment)
  - Escribir spec para verificar que no permite borrar de otros usuarios
  - _Requirements: INT-001-2.2, INT-001-2.3_

- [ ] INT-001-BOLT-007: Verificar configuración de base de datos de test
  - Verificar que `config/database.yml` tiene configuración para entorno test
  - Ejecutar `rails db:create RAILS_ENV=test` para crear base de datos de test
  - Ejecutar `rails db:schema:load RAILS_ENV=test` para cargar schema
  - _Requirements: INT-001-1.4_

- [ ] INT-001-BOLT-008: Ejecutar specs y verificar funcionamiento
  - Ejecutar `bundle exec rspec` para correr todos los specs
  - Verificar que todos los specs pasan exitosamente
  - Verificar que el output muestra resultados claros de pass/fail
  - _Requirements: INT-001-2.3, INT-001-2.4, INT-001-2.5_

- [ ] INT-001-BOLT-009: Crear documentación de testing
- [ ] 9.1 Crear guía de testing
  - Crear archivo `docs/TESTING.md` con guía completa
  - Documentar comandos para ejecutar specs (todos, por tipo, archivo específico, línea específica)
  - Documentar estructura básica para escribir nuevos specs
  - Documentar ejemplos de patrones comunes (Devise, mocking, jobs)
  - _Requirements: INT-001-3.1, INT-001-3.2, INT-001-3.3, INT-001-3.4, INT-001-3.5_

- [ ] 9.2 Actualizar README principal
  - Agregar sección de Testing en README.md
  - Incluir comando básico para ejecutar specs
  - Referenciar docs/TESTING.md para detalles completos
  - _Requirements: INT-001-3.1, INT-001-3.2_
