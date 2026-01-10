# Implementation Plan

- [x] 1. Set up database models and migrations
  - [x] 1.1 Create migration for syllabuses table
    - Create `db/migrate/XXXXXX_create_syllabuses.rb` with fields: teaching_assignment_id, start_date, academic_approach, status, llm_model, generation_duration_seconds, completed_at
    - Add unique index on teaching_assignment_id
    - _Requirements: 13.1, 13.2, 13.4_

  - [x] 1.2 Create migration for syllabus_sections table
    - Create `db/migrate/XXXXXX_create_syllabus_sections.rb` with fields: syllabus_id, section_type, position, status, content, error_message, generated_at, edited_at
    - Add unique index on [syllabus_id, section_type]
    - _Requirements: 3.2, 15.3_

  - [x] 1.3 Create migration for syllabus_weeks table
    - Create `db/migrate/XXXXXX_create_syllabus_weeks.rb` with fields: syllabus_id, week_number, week_type, start_date, end_date, capacity_indicator, learning_session, content_description, session_indicators, evaluation_instrument, edited_at
    - Add unique index on [syllabus_id, week_number]
    - _Requirements: 9.3, 9.6_

  - [x] 1.4 Create Syllabus model
    - Create `app/models/syllabus.rb` with associations, enums, and validations
    - Add `has_one :syllabus` to TeachingAssignment model
    - _Requirements: 13.2, 13.4_

  - [x] 1.5 Create SyllabusSection model
    - Create `app/models/syllabus_section.rb` with associations, enums for section_type and status
    - _Requirements: 3.1, 3.2_

  - [x] 1.6 Create SyllabusWeek model
    - Create `app/models/syllabus_week.rb` with associations, enums for week_type, validations
    - _Requirements: 9.1, 9.2_

- [ ] 2. Configure RubyLLM and ActionCable
  - [ ] 2.1 Add ruby_llm gem and configure
    - Add `gem "ruby_llm"` to Gemfile
    - Create `config/initializers/ruby_llm.rb` with OpenAI configuration
    - _Requirements: 5.1_

  - [ ] 2.2 Create SyllabusChannel for real-time updates
    - Create `app/channels/syllabus_channel.rb` with subscription and authorization
    - _Requirements: 5.2, 5.3_

  - [ ] 2.3 Add ActionCable JavaScript consumer setup
    - Ensure ActionCable consumer is properly configured in importmap
    - _Requirements: 5.2_

- [ ] 3. Implement syllabus generation service
  - [ ] 3.1 Create SyllabusGeneratorService base structure
    - Create `app/services/syllabus_generator_service.rb` with section configuration and initialization
    - Implement section placeholder creation and broadcast methods
    - _Requirements: 5.1, 5.4_

  - [ ] 3.2 Implement static content generation (Información General)
    - Generate Section I from existing data: course, didactic_unit, modular_certification, curriculum_plan, academic_program
    - _Requirements: 4.1, 4.2, 4.3_

  - [ ] 3.3 Implement LLM-based section generation
    - Create prompts for: Sumilla, Unidad de Competencia, Capacidades, Metodología, Ambientes y Recursos, Evaluación
    - Implement generate_with_llm method with RubyLLM
    - _Requirements: 6.1, 6.2, 6.3, 7.1, 7.2, 8.1, 8.2, 8.3, 10.1, 10.2, 11.1, 11.2, 12.1, 12.2_

  - [ ] 3.4 Create WeeklyScheduleGenerator service
    - Create `app/services/syllabus/weekly_schedule_generator.rb`
    - Implement indicator distribution across 16 weeks
    - Generate week content with LLM
    - Create recovery weeks (17 and 18)
    - _Requirements: 9.1, 9.2, 9.3, 9.4, 9.5_

- [ ] 4. Create background job for generation
  - [ ] 4.1 Create SyllabusGenerationJob
    - Create `app/jobs/syllabus_generation_job.rb`
    - Handle errors and update syllabus status on failure
    - _Requirements: 5.5, 13.1_

- [ ] 5. Implement controller and routes
  - [ ] 5.1 Add routes for syllabus resource
    - Add nested resource under courses in `config/routes.rb`
    - Include show, new, create, regenerate, and update_section actions
    - _Requirements: 1.1, 2.4_

  - [ ] 5.2 Create App::SyllabusController
    - Create `app/controllers/app/syllabus_controller.rb`
    - Implement show, new, create, regenerate, update_section actions
    - Add authorization checks for teaching assignment ownership
    - _Requirements: 1.3, 2.4, 15.1, 15.2_

- [ ] 6. Build UI components and views
  - [ ] 6.1 Update course show page with syllabus CTA
    - Modify `app/views/app/courses/show.html.erb` to show "Generar Sílabo" or "Ver Sílabo" based on existence
    - Wire up modal trigger for generation
    - _Requirements: 1.1, 1.2_

  - [ ] 6.2 Create generation modal partial
    - Create `app/views/app/syllabus/_generation_modal.html.erb`
    - Include start_date and academic_approach fields
    - Pre-populate start_date with academic period start date
    - _Requirements: 2.1, 2.2, 2.3_

  - [ ] 6.3 Create syllabus show view with real-time updates
    - Create `app/views/app/syllabus/show.html.erb`
    - Display status banner during generation
    - Render all sections with status indicators
    - _Requirements: 5.1, 5.3, 14.1_

  - [ ] 6.4 Create section partial with inline editing
    - Create `app/views/app/syllabus/_section.html.erb`
    - Show section title, status, and content
    - Enable inline editing when completed
    - _Requirements: 15.1, 15.2_

  - [ ] 6.5 Create weekly schedule table
    - Create `app/views/app/syllabus/_weekly_schedule.html.erb`
    - Render responsive table with all week columns
    - Create `app/views/app/syllabus/_week_row.html.erb` partial
    - _Requirements: 14.2, 9.3_

  - [ ] 6.6 Add print-friendly styles
    - Add print CSS in `app/assets/tailwind/application.css`
    - Ensure proper page breaks and table formatting
    - _Requirements: 14.3_

- [ ] 7. Create Stimulus controller for real-time updates
  - [ ] 7.1 Create syllabus_controller.js
    - Create `app/javascript/controllers/syllabus_controller.js`
    - Subscribe to SyllabusChannel on connect
    - Handle status, section_status, section_update, week_update, completed events
    - Update DOM elements based on received data
    - _Requirements: 5.2, 5.3, 5.4_

  - [ ] 7.2 Create section_editor_controller.js for inline editing
    - Create `app/javascript/controllers/section_editor_controller.js`
    - Enable contenteditable on edit click
    - Save changes via PATCH request
    - _Requirements: 15.1, 15.2_

- [ ] 8. Add localization strings
  - [ ] 8.1 Add Spanish translations for syllabus feature
    - Update `config/locales/es.yml` with all syllabus-related strings
    - Include section titles, status messages, button labels
    - _Requirements: All UI requirements_

- [ ] 9. Write tests
  - [ ] 9.1 Write model tests for Syllabus, SyllabusSection, SyllabusWeek
    - Test validations, associations, and enums
    - _Requirements: 3.1, 3.2, 9.1_

  - [ ] 9.2 Write service tests for SyllabusGeneratorService
    - Mock LLM responses
    - Test section generation flow
    - _Requirements: 5.1, 6.1, 9.4_

  - [ ] 9.3 Write controller tests for SyllabusController
    - Test authorization and CRUD operations
    - _Requirements: 1.3, 2.4_
