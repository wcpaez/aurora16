# Implementation Plan

- [x] 1. Extend TeachingAssignment model with scopes and delegations
  - Add `active` scope to filter courses in active academic periods
  - Add `finished` scope to filter courses in finished academic periods
  - Add delegations for `organization`, `didactic_unit`, `academic_period` through `course_offering`
  - Add helper methods `active?`, `finished?`, `display_name`
  - _Requirements: 1.1, 1.2, 1.4, 8.1, 8.2, 8.3_

- [x] 2. Create CourseService for business logic
  - Create `app/services/course_service.rb` with Result class
  - Implement `list_user_courses(user)` method
  - Implement `create_course(user:, organization_id:, academic_period_id:, didactic_unit_id:)` method
  - Implement `available_organizations`, `active_periods_for(organization)`, `available_units_for(period)` methods
  - _Requirements: 3.1, 4.1, 5.1_

- [x] 3. Create App::CoursesController
  - Create `app/controllers/app/courses_controller.rb`
  - Implement `index` action to load active and finished courses
  - Implement `show` action to load single course
  - Implement `new` action with wizard step logic
  - Implement `create` action using CourseService
  - Implement `set_wizard_step` action for wizard navigation
  - _Requirements: 1.1, 2.1, 2.2, 2.3, 2.4, 6.1, 6.2_

- [x] 4. Configure routes for courses
  - Add `resources :courses` inside `namespace :app` in routes.rb
  - Add `set_wizard_step` collection route for wizard
  - _Requirements: 1.1, 2.1_

- [x] 5. Create wizard helper methods
  - Add wizard step styling helpers to `design_system_helper.rb`
  - Add `wizard_step_circle_classes(step, current_step)` method
  - Add `wizard_step_label_classes(step, current_step)` method
  - _Requirements: 2.1, 2.2_

- [x] 6. Create wizard views
  - [x] 6.1 Create `app/views/app/courses/new.html.erb` wizard container
    - Two-column layout: progress on left, content on right
    - Include progress partial and step content
    - _Requirements: 2.1, 2.2_
  - [x] 6.2 Create `app/views/app/courses/_wizard/_progress.html.erb`
    - Vertical numbered steps with visual progress
    - Highlight completed and current steps
    - _Requirements: 2.1, 2.2_
  - [x] 6.3 Create `app/views/app/courses/_wizard/_step_1_organization.html.erb`
    - Grid of organization cards with logo and name
    - Selection state styling
    - Empty state message if no organizations
    - _Requirements: 3.1, 3.2, 3.3_
  - [x] 6.4 Create `app/views/app/courses/_wizard/_step_2_period.html.erb`
    - List of active periods for selected organization
    - Selection state styling
    - Empty state message if no active periods
    - _Requirements: 4.1, 4.2, 4.3_
  - [x] 6.5 Create `app/views/app/courses/_wizard/_step_3_unit.html.erb`
    - List of available didactic units
    - Show unit name, code, and curriculum plan
    - Empty state message if no units available
    - Confirmation button
    - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5_

- [x] 7. Create course index view (dashboard)
  - [x] 7.1 Create `app/views/app/courses/index.html.erb`
    - Section for active courses
    - Section for finished courses
    - Create course button
    - _Requirements: 1.1, 1.2, 8.3_
  - [x] 7.2 Create `app/views/app/courses/_course_card.html.erb`
    - Organization logo, unit name, period name
    - Status badge (active/finished)
    - Clickable card linking to show
    - _Requirements: 1.4, 8.1, 8.2_
  - [x] 7.3 Create `app/views/app/shared/_empty_state.html.erb`
    - Illustration, message, and CTA button
    - _Requirements: 1.3_

- [x] 8. Create course show view
  - Create `app/views/app/courses/show.html.erb`
  - Display organization with logo
  - Display academic period with dates
  - Display didactic unit with code
  - Display status badge prominently
  - Add breadcrumbs for navigation
  - _Requirements: 6.1, 6.2, 6.3_

- [x] 9. Implement course switcher dropdown
  - [x] 9.1 Create `app/views/app/shared/_course_switcher.html.erb`
    - Dropdown with active courses list
    - Show unit name and organization for each
    - Highlight current course
    - Link to all courses
    - _Requirements: 7.1, 7.2, 7.3, 7.4_
  - [x] 9.2 Update `app/views/app/shared/_navigation.html.erb`
    - Include course switcher when inside a course
    - Conditionally render based on `@current_course`
    - _Requirements: 7.5_

- [x] 10. Update dashboard to redirect to courses
  - Update `app/controllers/app/dashboard_controller.rb` to redirect to courses index
  - Or update `app/views/app/dashboard/index.html.erb` to show courses inline
  - _Requirements: 1.1_

- [x] 11. Add i18n translations
  - Add Spanish translations for all new views in `config/locales/es.yml`
  - Include page titles, labels, buttons, empty states, error messages
  - _Requirements: All_

- [ ] 12. Write controller tests
  - Test index action returns user's courses
  - Test show action returns correct course
  - Test create action creates course successfully
  - Test wizard step navigation
  - _Requirements: 1.1, 2.1, 5.5_

- [ ] 13. Write service tests
  - Test `list_user_courses` returns correct courses
  - Test `create_course` creates CourseOffering and TeachingAssignment
  - Test error handling for invalid data
  - _Requirements: 1.1, 5.5_
