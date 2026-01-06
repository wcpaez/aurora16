# Implementation Plan

- [x] 1. Create database schema for term delivery
  - [x] 1.1 Create academic_periods table migration
    - Create migration with name, code, start_date, end_date, status, description, organization_id
    - Add unique composite index on organization_id and code
    - Add composite index on organization_id and status
    - Add index on start_date for ordering
    - Add foreign key constraint to organizations
    - _Requirements: 1.1, 1.2, 1.3_

  - [x] 1.2 Create course_offerings table migration
    - Create migration with section_code, capacity, modality, academic_period_id, didactic_unit_id
    - Add unique composite index on academic_period_id, didactic_unit_id, and section_code
    - Add index on didactic_unit_id
    - Add foreign key constraints to academic_periods and didactic_units
    - _Requirements: 2.1, 2.2, 2.3_

  - [x] 1.3 Create teaching_assignments table migration
    - Create migration with course_offering_id, user_id, assigned_at
    - Add unique index on course_offering_id (one teacher per offering)
    - Add index on user_id
    - Add foreign key constraints to course_offerings and users
    - _Requirements: 5.2, 5.4_

- [x] 2. Implement AcademicPeriod model
  - Create AcademicPeriod model with belongs_to :organization
  - Add has_many :course_offerings association with dependent: :restrict_with_error
  - Add validations: name, code, start_date, end_date presence
  - Add code uniqueness validation scoped to organization_id
  - Add custom validation for date coherence (start_date < end_date)
  - Add enum for status (planned, active, finished)
  - Add scopes: by_organization, active_periods, recent_first
  - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5, 1.6, 1.7_

- [x] 3. Implement CourseOffering model
  - Create CourseOffering model with belongs_to :academic_period and :didactic_unit
  - Add has_one :teaching_assignment association with dependent: :destroy
  - Add delegations to organization, curriculum_plan, modular_certification
  - Add validations: section_code presence, uniqueness scoped to period and unit
  - Add capacity numericality validation (greater than 0, allow nil)
  - Add enum for modality (in_person, virtual, hybrid)
  - Add scopes: for_period, without_teacher, with_teacher
  - Add helper methods: full_code, has_teacher?
  - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5, 2.7_

- [x] 4. Implement TeachingAssignment model
  - Create TeachingAssignment model with belongs_to :course_offering and :user
  - Add uniqueness validation for user_id scoped to course_offering_id
  - Add custom validation for course_offering in active period
  - Add scopes: for_user, for_period
  - _Requirements: 5.3, 5.4, 5.5_

- [x] 5. Add associations to existing models
  - Add has_many :academic_periods to Organization model
  - Add has_many :course_offerings to DidacticUnit model
  - _Requirements: 1.1, 2.1_

- [x] 6. Create TeachingAssignmentService
  - Create service class in app/services/term_delivery/
  - Implement available_offerings method to query offerings without teacher
  - Implement assign_teacher method to create teaching assignment
  - Implement offering_available? method to check availability
  - Add validations for active period and existing assignment
  - _Requirements: 5.1, 5.2, 5.3, 5.5_

- [x] 7. Create base controller for term delivery
  - Create App::TermDelivery::BaseController inheriting from App::BaseController
  - Add before_action :require_admin! with exceptions for index and show
  - _Requirements: 6.1, 6.2, 6.3_

- [x] 8. Create AcademicPeriodsController and views
  - [x] 8.1 Create AcademicPeriodsController with CRUD actions
    - Create controller inheriting from TermDelivery::BaseController
    - Implement index, show, new, create, edit, update, destroy actions
    - Add strong parameters for academic_period attributes
    - Handle deletion errors for periods with associated offerings
    - Calculate and display statistics in show action
    - _Requirements: 1.1, 1.5, 1.6, 1.7, 4.1, 4.4, 6.1, 6.2_

  - [x] 8.2 Create academic period views
    - Create index view with period cards ordered by start_date desc
    - Create show view with statistics and course offerings list
    - Create form partial with date pickers and status select
    - Create period card partial for reusable display
    - Create statistics partial showing period metrics
    - Use Aurora16 design system components
    - _Requirements: 1.6, 4.1, 4.3, 4.4_

- [x] 9. Create CourseOfferingsController and views
  - [x] 9.1 Create CourseOfferingsController with CRUD actions
    - Create controller with index, show, new, create, edit, update, destroy actions
    - Add strong parameters for course_offering attributes
    - Handle deletion errors for offerings with teaching assignments
    - Implement available_didactic_units helper for form selector
    - _Requirements: 2.1, 2.6, 2.7, 2.8, 6.1, 6.2_

  - [x] 9.2 Create course offering views
    - Create index view grouped by modular certification
    - Create show view with offering details and teacher status
    - Create form partial with didactic unit selector and modality select
    - Create offering card partial with teacher assignment indicator
    - Create didactic unit selector partial filterable by curriculum plan
    - Use Aurora16 design system components
    - _Requirements: 2.6, 2.7, 3.1, 3.2, 3.3, 4.2, 4.3_

- [ ] 10. Add term delivery routes
  - Add namespace for app/term_delivery
  - Add nested resources: organizations > academic_periods > course_offerings
  - _Requirements: All_

- [ ] 11. Add navigation links to term delivery
  - Add term delivery section to app navigation
  - Add breadcrumbs for hierarchical navigation
  - Ensure links are only visible to admin users
  - _Requirements: 6.1_

- [ ] 12. Create seed data for development
  - Create sample academic periods for existing organizations
  - Create sample course offerings linked to existing didactic units
  - Create sample teaching assignments for testing
  - _Requirements: All (for testing)_

- [ ] 13. Write model tests
  - [ ] 13.1 Write AcademicPeriod model tests
    - Test validations (name, code, dates presence)
    - Test code uniqueness within organization
    - Test date coherence validation
    - Test status enum
    - Test scopes (by_organization, active_periods, recent_first)
    - Test association restrictions on deletion
    - _Requirements: 1.1, 1.2, 1.3, 1.5, 1.7_

  - [ ] 13.2 Write CourseOffering model tests
    - Test validations (section_code presence, uniqueness)
    - Test modality enum
    - Test scopes (for_period, without_teacher, with_teacher)
    - Test helper methods (full_code, has_teacher?)
    - _Requirements: 2.1, 2.2, 2.3, 2.5_

  - [ ] 13.3 Write TeachingAssignment model tests
    - Test uniqueness validation
    - Test active period validation
    - Test scopes (for_user, for_period)
    - _Requirements: 5.3, 5.4, 5.5_

- [ ] 14. Write service tests
  - [ ] 14.1 Write TeachingAssignmentService tests
    - Test available_offerings returns correct offerings
    - Test assign_teacher creates assignment successfully
    - Test assign_teacher returns nil for invalid cases
    - Test offering_available? returns correct boolean
    - _Requirements: 5.1, 5.2, 5.3, 5.5_

- [ ] 15. Write controller tests
  - [ ] 15.1 Write authorization tests
    - Test admin-only access to create, update, destroy actions
    - Test read access for authenticated non-admin users
    - Test redirect behavior for unauthorized access
    - _Requirements: 6.1, 6.2, 6.3_

  - [ ] 15.2 Write CRUD operation tests for each controller
    - Test successful creation, update, deletion
    - Test error handling for invalid data
    - Test deletion restriction errors
    - _Requirements: All_

