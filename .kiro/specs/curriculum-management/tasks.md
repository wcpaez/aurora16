# Implementation Plan

- [x] 1. Add admin field to User model and create base controller
  - Add migration to add `admin` boolean field to users table (default: false)
  - Update User model with admin scope and helper methods
  - Create `App::CurriculumManagement::BaseController` with admin authorization
  - _Requirements: 7.1, 7.2, 7.3, 7.4_

- [x] 2. Create database schema for curriculum management
  - [x] 2.1 Create organizations table migration
    - Create migration with name, description, timestamps
    - Add unique index on name
    - _Requirements: 1.1, 1.2_

  - [x] 2.2 Create academic_programs table migration
    - Create migration with name, code, description, active, organization_id
    - Add unique index on code
    - Add composite index on organization_id and active
    - Add foreign key constraint to organizations
    - _Requirements: 2.1, 2.2, 2.4_

  - [x] 2.3 Create curriculum_plans table migration
    - Create migration with name, duration_years, total_credits, active_from, active_until, active, approved_by, approval_date, academic_program_id
    - Add composite index on academic_program_id and active
    - Add foreign key constraint to academic_programs
    - _Requirements: 3.1, 3.2, 3.3, 3.5_

  - [x] 2.4 Create modular_certifications table migration
    - Create migration with name, position, duration_hours, competencies, curriculum_plan_id
    - Add unique composite index on curriculum_plan_id and position
    - Add foreign key constraint to curriculum_plans
    - _Requirements: 4.1, 4.2, 4.4_

  - [x] 2.5 Create didactic_units table migration
    - Create migration with name, code, credits, total_hours, recommended_semester, learning_outcomes, modular_certification_id, curriculum_plan_id
    - Add unique composite index on curriculum_plan_id and code
    - Add index on modular_certification_id
    - Add foreign key constraints to modular_certifications and curriculum_plans
    - _Requirements: 5.1, 5.2, 5.3, 5.4_

- [x] 3. Create Active Storage configuration for organization logos
  - [x] 3.1 Install and configure Active Storage
    - Run Active Storage installation if not already installed
    - Configure storage backends (local for development, S3-compatible for production)
    - _Requirements: 1.3_

  - [x] 3.2 Define logo variants
    - Configure image variants in Active Storage (thumbnail: 200x200, medium: 400x400, large: 800x800)
    - _Requirements: 1.5_

- [x] 4. Implement Organization model and validations
  - Create Organization model with has_one_attached :logo
  - Add validations: name presence and uniqueness
  - Add logo validations: content_type and size (max 5MB)
  - Add has_many :academic_programs association with dependent: :restrict_with_error
  - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5, 1.8_

- [x] 5. Implement AcademicProgram model and validations
  - Create AcademicProgram model with belongs_to :organization
  - Add validations: name, code, organization presence; code uniqueness
  - Add has_many :curriculum_plans association with dependent: :restrict_with_error
  - Add scopes: active, by_organization
  - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5_

- [x] 6. Implement CurriculumPlan model with complex validations
  - [x] 6.1 Create CurriculumPlan model with associations
    - Add belongs_to :academic_program
    - Add has_many :modular_certifications and :didactic_units with dependent: :restrict_with_error
    - _Requirements: 3.1, 3.6_

  - [x] 6.2 Add validations and business logic
    - Add presence validations for name, duration_years, total_credits, active_from, active_until
    - Add numericality validations for duration_years and total_credits
    - Add custom validation for date coherence (active_from < active_until)
    - Add custom validation for single active plan per program
    - Add before_save callback to deactivate other plans when marking as active
    - Add scopes: active, historical, for_program
    - _Requirements: 3.1, 3.2, 3.3, 3.4_

- [x] 7. Implement ModularCertification model
  - Create ModularCertification model with belongs_to :curriculum_plan
  - Add has_many :didactic_units association with dependent: :restrict_with_error
  - Add validations: name presence, position presence and uniqueness scoped to curriculum_plan_id
  - Add default_scope to order by position ascending
  - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5_

- [x] 8. Implement DidacticUnit model
  - Create DidacticUnit model with belongs_to :modular_certification and :curriculum_plan
  - Add validations: name presence, code presence and uniqueness scoped to curriculum_plan_id
  - _Requirements: 5.1, 5.2, 5.3, 5.4_

- [ ] 9. Create Organizations controller and views
  - [x] 9.1 Create OrganizationsController with CRUD actions
    - Create controller inheriting from CurriculumManagement::BaseController
    - Implement index, show, new, create, edit, update, destroy actions
    - Add strong parameters for organization attributes including logo
    - Handle deletion errors for organizations with associated programs
    - _Requirements: 1.2, 1.6, 1.7, 1.8, 7.1, 7.2_

  - [x] 9.2 Create organization views
    - Create index view with organization cards showing thumbnail logos
    - Create show view with large logo and organization details
    - Create form partial with logo upload (drag-and-drop using Stimulus)
    - Create organization card partial for reusable display
    - Use Aurora16 design system components (cards, buttons, inputs)
    - _Requirements: 1.3, 1.5, 1.7_

- [x] 10. Create AcademicPrograms controller and views
  - [x] 10.1 Create AcademicProgramsController with CRUD actions
    - Create controller with index, show, new, create, edit, update, destroy actions
    - Add strong parameters for program attributes
    - Handle deletion errors for programs with associated plans
    - Group programs by organization in index view
    - _Requirements: 2.1, 2.3, 2.4, 2.5, 7.1, 7.2_

  - [x] 10.2 Create academic program views
    - Create index view grouped by organization
    - Create show view with program details and associated plans
    - Create form partial with organization selection
    - Use Aurora16 design system components
    - _Requirements: 2.3_

- [x] 11. Create CurriculumPlans controller and views
  - [x] 11.1 Create CurriculumPlansController with CRUD actions
    - Create controller with index, show, new, create, edit, update, destroy actions
    - Add strong parameters for plan attributes including approval fields
    - Implement hierarchical show view with modules and units
    - Calculate and display statistics (total modules, total units)
    - _Requirements: 3.1, 3.6, 6.1, 6.2, 6.4, 7.1, 7.2_

  - [x] 11.2 Create curriculum plan views
    - Create index view showing active and historical plans
    - Create hierarchical show view with collapsible tree structure
    - Create form partial with date pickers and approval fields
    - Create statistics partial showing plan metrics
    - Use Aurora16 design system components
    - _Requirements: 6.1, 6.2, 6.3, 6.4_

- [x] 12. Create ModularCertifications controller and views
  - [x] 12.1 Create ModularCertificationsController with CRUD actions
    - Create controller with new, create, edit, update, destroy actions (nested under plans)
    - Add strong parameters for module attributes
    - Handle deletion errors for modules with associated units
    - Implement position management for ordering
    - _Requirements: 4.1, 4.2, 4.3, 4.5, 7.1, 7.2_

  - [x] 12.2 Create modular certification views
    - Create form partial with position input and competencies textarea
    - Create module card partial for hierarchical display
    - Use Aurora16 design system components
    - _Requirements: 6.2, 6.3_

- [x] 13. Create DidacticUnits controller and views
  - [x] 13.1 Create DidacticUnitsController with CRUD actions
    - Create controller with new, create, edit, update, destroy actions (nested under modules)
    - Add strong parameters for unit attributes
    - Implement filtering by module
    - _Requirements: 5.1, 5.2, 5.3, 5.4, 6.5, 7.1, 7.2_

  - [x] 13.2 Create didactic unit views
    - Create form partial with code, semester, and learning outcomes fields
    - Create unit card partial for hierarchical display
    - Use Aurora16 design system components
    - _Requirements: 6.3_

- [ ] 14. Implement logo upload with Stimulus controller
  - Create Stimulus controller for drag-and-drop logo upload
  - Add file preview before upload
  - Add file validation feedback (size, format)
  - Integrate with organization form
  - _Requirements: 1.3, 1.4, 1.5_

- [ ] 15. Add curriculum management routes
  - Add namespace for app/curriculum_management
  - Add nested resources for the hierarchy (organizations > programs > plans > modules > units)
  - Configure routes for logo variants
  - _Requirements: All_

- [ ] 16. Implement audit logging for admin actions
  - Add logging to controllers for create, update, destroy actions
  - Log admin user ID, action type, and timestamp
  - Store logs in Rails logger with structured format
  - _Requirements: 7.4, 7.5_

- [ ] 17. Add navigation links to curriculum management
  - Add curriculum management section to app navigation
  - Add breadcrumbs for hierarchical navigation
  - Ensure links are only visible to admin users
  - _Requirements: 7.1_

- [ ] 18. Create seed data for development
  - Create sample organizations with logos
  - Create sample academic programs
  - Create sample curriculum plans with modules and units
  - Create at least one admin user for testing
  - _Requirements: All (for testing)_

- [ ]* 19. Write model tests
  - [ ]* 19.1 Write Organization model tests
    - Test validations (name presence, uniqueness)
    - Test logo validations (content type, size)
    - Test association restrictions on deletion
    - _Requirements: 1.1, 1.2, 1.4, 1.8_

  - [ ]* 19.2 Write AcademicProgram model tests
    - Test validations (name, code, organization presence)
    - Test scopes (active, by_organization)
    - Test association restrictions on deletion
    - _Requirements: 2.1, 2.2, 2.4, 2.5_

  - [ ]* 19.3 Write CurriculumPlan model tests
    - Test date coherence validation
    - Test single active plan validation
    - Test automatic deactivation of other plans
    - Test scopes (active, historical, for_program)
    - _Requirements: 3.2, 3.3, 3.4_

  - [ ]* 19.4 Write ModularCertification model tests
    - Test position uniqueness within plan
    - Test default ordering by position
    - Test association restrictions on deletion
    - _Requirements: 4.2, 4.3, 4.5_

  - [ ]* 19.5 Write DidacticUnit model tests
    - Test code uniqueness within plan
    - Test dual foreign key associations
    - _Requirements: 5.1, 5.2_

- [ ]* 20. Write controller tests
  - [ ]* 20.1 Write authorization tests
    - Test admin-only access to create, update, destroy actions
    - Test read access for authenticated non-admin users
    - Test redirect behavior for unauthorized access
    - _Requirements: 7.1, 7.2, 7.3_

  - [ ]* 20.2 Write CRUD operation tests for each controller
    - Test successful creation, update, deletion
    - Test error handling for invalid data
    - Test deletion restriction errors
    - _Requirements: All_

- [ ]* 21. Write integration tests
  - [ ]* 21.1 Test complete curriculum creation flow
    - Test creating organization → program → plan → module → unit
    - Test hierarchical display of complete curriculum
    - _Requirements: All_

  - [ ]* 21.2 Test logo upload and display
    - Test logo upload with valid file
    - Test logo validation errors
    - Test variant generation and display
    - _Requirements: 1.3, 1.4, 1.5, 1.7_
