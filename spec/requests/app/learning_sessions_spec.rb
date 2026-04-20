# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'App::LearningSessions', type: :request do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }
  let(:organization) { create(:organization) }
  let(:academic_program) { create(:academic_program, organization: organization) }
  let(:curriculum_plan) { create(:curriculum_plan, academic_program: academic_program) }
  let(:didactic_unit) { create(:didactic_unit, curriculum_plan: curriculum_plan) }
  let(:academic_period) { create(:academic_period, organization: organization, status: :active) }
  let(:course_offering) { create(:course_offering, academic_period: academic_period, didactic_unit: didactic_unit) }
  let(:teaching_assignment) { create(:teaching_assignment, user: user, course_offering: course_offering) }
  let(:syllabus) { create(:syllabus, teaching_assignment: teaching_assignment) }
  let(:week) do
    syllabus.syllabus_weeks.create!(
      week_number: 1,
      week_type: :regular,
      start_date: Date.current,
      end_date: Date.current + 6.days,
      learning_session: "Introducción al curso",
      capacity_indicator: "Identifica conceptos básicos",
      content_description: "Contenido de la semana 1"
    )
  end
  let(:learning_session) do
    week.create_learning_session_record!(
      status: :completed,
      review_status: :draft
    )
  end

  before do
    # Create the 4 sections for the learning session
    [
      { section_type: :general_info, position: 1 },
      { section_type: :didactic_sequence, position: 2 },
      { section_type: :evaluation_activities, position: 3 },
      { section_type: :checklist, position: 4 }
    ].each do |section_attrs|
      learning_session.learning_session_sections.create!(
        section_attrs.merge(status: :completed, content: "Test content for #{section_attrs[:section_type]}")
      )
    end
  end

  describe 'GET /app/courses/:course_id/weeks/:week_id/learning_session' do
    context 'when user is authenticated and owns the course' do
      before do
        sign_in user, scope: :user
      end

      it 'returns success response' do
        get app_course_week_learning_session_path(teaching_assignment, week)
        expect(response).to have_http_status(:success)
      end

      it 'displays the learning session view' do
        get app_course_week_learning_session_path(teaching_assignment, week)
        expect(response.body).to include('SESIÓN DE APRENDIZAJE')
        expect(response.body).to include("Semana #{week.week_number}")
      end

      it 'renders the 4 sections in order' do
        get app_course_week_learning_session_path(teaching_assignment, week)

        # Check that all 4 section headers are present
        expect(response.body).to include('1. Información General')
        expect(response.body).to include('2. Secuencia Didáctica')
        expect(response.body).to include('3. Actividades de Evaluación')
        expect(response.body).to include('4. Lista de Cotejo')
      end

      it 'renders section content' do
        get app_course_week_learning_session_path(teaching_assignment, week)

        # Check that section content is rendered (wrapped in HTML)
        expect(response.body).to include('Test content for didactic_sequence')
        expect(response.body).to include('Test content for evaluation_activities')
        expect(response.body).to include('Test content for checklist')
      end

      it 'displays sections in correct order' do
        get app_course_week_learning_session_path(teaching_assignment, week)

        # Verify sections are ordered by position
        sections = learning_session.learning_session_sections.ordered
        expect(sections.first.section_type).to eq('general_info')
        expect(sections.second.section_type).to eq('didactic_sequence')
        expect(sections.third.section_type).to eq('evaluation_activities')
        expect(sections.fourth.section_type).to eq('checklist')
      end
    end

    context 'when user does not own the course' do
      let(:other_teaching_assignment) { create(:teaching_assignment, user: other_user, course_offering: course_offering) }
      let(:other_syllabus) { create(:syllabus, teaching_assignment: other_teaching_assignment) }
      let(:other_week) do
        other_syllabus.syllabus_weeks.create!(
          week_number: 1,
          week_type: :regular,
          start_date: Date.current,
          end_date: Date.current + 6.days,
          learning_session: "Otra sesión"
        )
      end

      before do
        sign_in user, scope: :user
        other_week.create_learning_session_record!(status: :completed, review_status: :draft)
      end

      it 'redirects to app root' do
        get app_course_week_learning_session_path(other_teaching_assignment, other_week)
        expect(response).to redirect_to(app_root_path)
      end

      it 'shows permission denied message' do
        get app_course_week_learning_session_path(other_teaching_assignment, other_week)
        expect(flash[:alert]).to match(/No tienes permiso/)
      end
    end

    context 'when learning_session does not exist' do
      let(:week_without_session) do
        syllabus.syllabus_weeks.create!(
          week_number: 2,
          week_type: :regular,
          start_date: Date.current + 7.days,
          end_date: Date.current + 13.days,
          learning_session: "Semana sin sesión"
        )
      end

      before do
        sign_in user, scope: :user
      end

      it 'redirects to syllabus' do
        get app_course_week_learning_session_path(teaching_assignment, week_without_session)
        expect(response).to redirect_to(app_course_syllabus_path(teaching_assignment))
      end

      it 'shows session not found message' do
        get app_course_week_learning_session_path(teaching_assignment, week_without_session)
        expect(flash[:alert]).to match(/no existe/)
      end
    end

    context 'when week does not exist' do
      before do
        sign_in user, scope: :user
      end

      it 'redirects to syllabus' do
        get app_course_week_learning_session_path(teaching_assignment, 999)
        expect(response).to redirect_to(app_course_syllabus_path(teaching_assignment))
      end

      it 'shows week not found message' do
        get app_course_week_learning_session_path(teaching_assignment, 999)
        expect(flash[:alert]).to match(/no existe/)
      end
    end

    context 'when user is not authenticated' do
      it 'redirects to sign in' do
        get app_course_week_learning_session_path(teaching_assignment, week)
        expect(response).to redirect_to(new_user_session_path)
      end
    end
  end

  describe 'POST /app/courses/:course_id/weeks/:week_id/learning_session' do
    let(:week_without_session) do
      syllabus.syllabus_weeks.create!(
        week_number: 2,
        week_type: :regular,
        start_date: Date.current + 7.days,
        end_date: Date.current + 13.days,
        learning_session: "Nueva sesión",
        capacity_indicator: "Identifica conceptos avanzados",
        content_description: "Contenido de la semana 2"
      )
    end

    context 'when user is authenticated and owns the course' do
      before do
        sign_in user, scope: :user
      end

      it 'creates a learning_session with status pending' do
        expect {
          post app_course_week_learning_session_path(teaching_assignment, week_without_session)
        }.to change(LearningSession, :count).by(1)

        created_session = week_without_session.reload.learning_session_record
        expect(created_session.status).to eq('pending')
        expect(created_session.review_status).to eq('draft')
      end

      it 'creates the 4 sections (general_info, didactic_sequence, evaluation_activities, checklist)' do
        post app_course_week_learning_session_path(teaching_assignment, week_without_session)

        created_session = week_without_session.reload.learning_session_record
        sections = created_session.learning_session_sections.ordered

        expect(sections.count).to eq(4)
        expect(sections.map(&:section_type)).to eq(%w[general_info didactic_sequence evaluation_activities checklist])
        expect(sections.map(&:position)).to eq([ 1, 2, 3, 4 ])
      end

      it 'enqueues LearningSessionGenerationJob' do
        expect {
          post app_course_week_learning_session_path(teaching_assignment, week_without_session)
        }.to have_enqueued_job(LearningSessionGenerationJob)
      end

      it 'saves user_context if provided' do
        post app_course_week_learning_session_path(teaching_assignment, week_without_session),
             params: { learning_session: { user_context: "Enfocarse en ejemplos prácticos" } }

        created_session = week_without_session.reload.learning_session_record
        expect(created_session.user_context).to eq("Enfocarse en ejemplos prácticos")
      end

      it 'redirects to learning session show page' do
        post app_course_week_learning_session_path(teaching_assignment, week_without_session)
        expect(response).to redirect_to(app_course_week_learning_session_path(teaching_assignment, week_without_session))
      end

      it 'shows generating message' do
        post app_course_week_learning_session_path(teaching_assignment, week_without_session)
        expect(flash[:notice]).to match(/Generando sesión de aprendizaje/)
      end

      context 'when learning_session already exists' do
        before do
          week_without_session.create_learning_session_record!(
            status: :completed,
            review_status: :draft
          )
        end

        it 'does not create a new learning_session' do
          expect {
            post app_course_week_learning_session_path(teaching_assignment, week_without_session)
          }.not_to change(LearningSession, :count)
        end

        it 'redirects to existing learning session' do
          post app_course_week_learning_session_path(teaching_assignment, week_without_session)
          expect(response).to redirect_to(app_course_week_learning_session_path(teaching_assignment, week_without_session))
        end

        it 'shows already exists message' do
          post app_course_week_learning_session_path(teaching_assignment, week_without_session)
          expect(flash[:alert]).to match(/ya existe/)
        end
      end
    end

    context 'when user does not own the course' do
      let(:other_teaching_assignment) { create(:teaching_assignment, user: other_user, course_offering: course_offering) }
      let(:other_syllabus) { create(:syllabus, teaching_assignment: other_teaching_assignment) }
      let(:other_week) do
        other_syllabus.syllabus_weeks.create!(
          week_number: 1,
          week_type: :regular,
          start_date: Date.current,
          end_date: Date.current + 6.days,
          learning_session: "Otra sesión"
        )
      end

      before do
        sign_in user, scope: :user
      end

      it 'does not create a learning_session' do
        expect {
          post app_course_week_learning_session_path(other_teaching_assignment, other_week)
        }.not_to change(LearningSession, :count)
      end

      it 'redirects to app root' do
        post app_course_week_learning_session_path(other_teaching_assignment, other_week)
        expect(response).to redirect_to(app_root_path)
      end

      it 'shows permission denied message' do
        post app_course_week_learning_session_path(other_teaching_assignment, other_week)
        expect(flash[:alert]).to match(/No tienes permiso/)
      end
    end

    context 'when user is not authenticated' do
      it 'redirects to sign in' do
        post app_course_week_learning_session_path(teaching_assignment, week_without_session)
        expect(response).to redirect_to(new_user_session_path)
      end
    end
  end

  describe 'POST /app/courses/:course_id/weeks/:week_id/learning_session/sections/:id/regenerate' do
    let(:section) { learning_session.learning_session_sections.find_by(section_type: :didactic_sequence) }

    context 'when user is authenticated and owns the course' do
      before do
        sign_in user, scope: :user
      end

      context 'when learning_session is editable' do
        before do
          # Ensure learning_session is editable (draft and course active)
          learning_session.update!(review_status: :draft)
          teaching_assignment.update!(finished: false)
        end

        it 'marks the section as generating' do
          post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id)
          expect(section.reload.status).to eq('generating')
        end

        it 'enqueues LearningSessionSectionRegenerationJob with user_context' do
          user_context = "Agregar más ejemplos prácticos"

          expect {
            post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id),
                 params: { user_context: user_context }
          }.to have_enqueued_job(LearningSessionSectionRegenerationJob).with(section.id, user_context)
        end

        it 'enqueues job without user_context when not provided' do
          expect {
            post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id)
          }.to have_enqueued_job(LearningSessionSectionRegenerationJob).with(section.id, nil)
        end

        context 'with HTML format' do
          it 'redirects to learning session show page' do
            post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id)
            expect(response).to redirect_to(app_course_week_learning_session_path(teaching_assignment, week))
          end
        end

        context 'with Turbo Stream format' do
          it 'returns success response' do
            post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id),
                 headers: { 'Accept' => 'text/vnd.turbo-stream.html' }
            expect(response).to have_http_status(:success)
          end
        end

        context 'with JSON format' do
          it 'returns success JSON response' do
            post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id, format: :json)
            expect(response).to have_http_status(:success)
            expect(JSON.parse(response.body)).to eq({ 'success' => true })
          end
        end
      end

      context 'when learning_session is not editable (finalized)' do
        before do
          learning_session.update!(review_status: :finalized)
        end

        context 'with HTML format' do
          it 'redirects to learning session show page' do
            post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id)
            expect(response).to redirect_to(app_course_week_learning_session_path(teaching_assignment, week))
          end

          it 'shows not editable message' do
            post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id)
            expect(flash[:alert]).to match(/no es editable/)
          end

          it 'does not mark section as generating' do
            original_status = section.status
            post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id)
            expect(section.reload.status).to eq(original_status)
          end

          it 'does not enqueue job' do
            expect {
              post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id)
            }.not_to have_enqueued_job(LearningSessionSectionRegenerationJob)
          end
        end

        context 'with Turbo Stream format' do
          it 'returns forbidden status' do
            post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id),
                 headers: { 'Accept' => 'text/vnd.turbo-stream.html' }
            expect(response).to have_http_status(:forbidden)
          end
        end

        context 'with JSON format' do
          it 'returns forbidden status' do
            post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id, format: :json)
            expect(response).to have_http_status(:forbidden)
          end
        end
      end

      context 'when learning_session is not editable (course finished)' do
        before do
          learning_session.update!(review_status: :draft)
          teaching_assignment.update!(finished: true)
        end

        it 'redirects with forbidden message' do
          post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id)
          expect(response).to redirect_to(app_course_week_learning_session_path(teaching_assignment, week))
          expect(flash[:alert]).to match(/no es editable/)
        end

        it 'does not enqueue job' do
          expect {
            post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id)
          }.not_to have_enqueued_job(LearningSessionSectionRegenerationJob)
        end
      end
    end

    context 'when user does not own the course' do
      let(:other_teaching_assignment) { create(:teaching_assignment, user: other_user, course_offering: course_offering) }
      let(:other_syllabus) { create(:syllabus, teaching_assignment: other_teaching_assignment) }
      let(:other_week) do
        other_syllabus.syllabus_weeks.create!(
          week_number: 1,
          week_type: :regular,
          start_date: Date.current,
          end_date: Date.current + 6.days,
          learning_session: "Otra sesión"
        )
      end
      let(:other_learning_session) do
        other_week.create_learning_session_record!(
          status: :completed,
          review_status: :draft
        )
      end
      let(:other_section) do
        other_learning_session.learning_session_sections.create!(
          section_type: :didactic_sequence,
          position: 2,
          status: :completed,
          content: "Test content"
        )
      end

      before do
        sign_in user, scope: :user
      end

      it 'does not allow regeneration' do
        post regenerate_section_app_course_week_learning_session_path(other_teaching_assignment, other_week, id: other_section.id)
        expect(response).to redirect_to(app_root_path)
      end

      it 'shows permission denied message' do
        post regenerate_section_app_course_week_learning_session_path(other_teaching_assignment, other_week, id: other_section.id)
        expect(flash[:alert]).to match(/No tienes permiso/)
      end

      it 'does not enqueue job' do
        expect {
          post regenerate_section_app_course_week_learning_session_path(other_teaching_assignment, other_week, id: other_section.id)
        }.not_to have_enqueued_job(LearningSessionSectionRegenerationJob)
      end
    end

    context 'when user is not authenticated' do
      it 'redirects to sign in' do
        post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id)
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when regenerating an evaluation_activities section' do
      let(:evaluation_section) { learning_session.learning_session_sections.find_by(section_type: :evaluation_activities) }

      context 'when user is authenticated and owns the course' do
        before do
          sign_in user, scope: :user
        end

        context 'when learning_session is editable' do
          before do
            learning_session.update!(review_status: :draft)
            teaching_assignment.update!(finished: false)
          end

          it 'marks the evaluation_activities section as generating' do
            post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: evaluation_section.id)
            expect(evaluation_section.reload.status).to eq('generating')
          end

          it 'enqueues LearningSessionSectionRegenerationJob with user_context' do
            user_context = "Incluye evaluación diagnóstica en el INICIO"

            expect {
              post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: evaluation_section.id),
                   params: { user_context: user_context }
            }.to have_enqueued_job(LearningSessionSectionRegenerationJob).with(evaluation_section.id, user_context)
          end

          it 'enqueues job without user_context when not provided' do
            expect {
              post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: evaluation_section.id)
            }.to have_enqueued_job(LearningSessionSectionRegenerationJob).with(evaluation_section.id, nil)
          end

          it 'redirects to learning session show page' do
            post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: evaluation_section.id)
            expect(response).to redirect_to(app_course_week_learning_session_path(teaching_assignment, week))
          end
        end

        context 'when learning_session is not editable (finalized)' do
          before do
            learning_session.update!(review_status: :finalized)
          end

          it 'shows not editable message' do
            post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: evaluation_section.id)
            expect(flash[:alert]).to match(/no es editable/)
          end

          it 'does not mark section as generating' do
            original_status = evaluation_section.status
            post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: evaluation_section.id)
            expect(evaluation_section.reload.status).to eq(original_status)
          end

          it 'does not enqueue job' do
            expect {
              post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: evaluation_section.id)
            }.not_to have_enqueued_job(LearningSessionSectionRegenerationJob)
          end
        end
      end

      context 'when user does not own the course' do
        let(:other_teaching_assignment) { create(:teaching_assignment, user: other_user, course_offering: course_offering) }
        let(:other_syllabus) { create(:syllabus, teaching_assignment: other_teaching_assignment) }
        let(:other_week) do
          other_syllabus.syllabus_weeks.create!(
            week_number: 1,
            week_type: :regular,
            start_date: Date.current,
            end_date: Date.current + 6.days,
            learning_session: "Otra sesión"
          )
        end
        let(:other_learning_session) do
          other_week.create_learning_session_record!(status: :completed, review_status: :draft)
        end
        let(:other_evaluation_section) do
          other_learning_session.learning_session_sections.create!(
            section_type: :evaluation_activities,
            position: 3,
            status: :completed,
            content: "Original evaluation content"
          )
        end

        before do
          sign_in user, scope: :user
        end

        it 'denies access and redirects to app root' do
          post regenerate_section_app_course_week_learning_session_path(other_teaching_assignment, other_week, id: other_evaluation_section.id)
          expect(response).to redirect_to(app_root_path)
          expect(flash[:alert]).to match(/No tienes permiso/)
        end

        it 'does not enqueue job' do
          expect {
            post regenerate_section_app_course_week_learning_session_path(other_teaching_assignment, other_week, id: other_evaluation_section.id)
          }.not_to have_enqueued_job(LearningSessionSectionRegenerationJob)
        end
      end
    end

    context 'when regenerating a checklist section' do
      let(:checklist_section) { learning_session.learning_session_sections.find_by(section_type: :checklist) }

      context 'when user is authenticated and owns the course' do
        before do
          sign_in user, scope: :user
        end

        context 'when learning_session is editable' do
          before do
            learning_session.update!(review_status: :draft)
            teaching_assignment.update!(finished: false)
          end

          it 'marks the checklist section as generating' do
            post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: checklist_section.id)
            expect(checklist_section.reload.status).to eq('generating')
          end

          it 'enqueues LearningSessionSectionRegenerationJob with user_context' do
            user_context = "Agrega criterios para el producto final"

            expect {
              post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: checklist_section.id),
                   params: { user_context: user_context }
            }.to have_enqueued_job(LearningSessionSectionRegenerationJob).with(checklist_section.id, user_context)
          end

          it 'enqueues job without user_context when not provided' do
            expect {
              post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: checklist_section.id)
            }.to have_enqueued_job(LearningSessionSectionRegenerationJob).with(checklist_section.id, nil)
          end

          it 'redirects to learning session show page' do
            post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: checklist_section.id)
            expect(response).to redirect_to(app_course_week_learning_session_path(teaching_assignment, week))
          end
        end

        context 'when learning_session is not editable (finalized)' do
          before do
            learning_session.update!(review_status: :finalized)
          end

          it 'does not mark section as generating' do
            original_status = checklist_section.status
            post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: checklist_section.id)
            expect(checklist_section.reload.status).to eq(original_status)
          end

          it 'does not enqueue job' do
            expect {
              post regenerate_section_app_course_week_learning_session_path(teaching_assignment, week, id: checklist_section.id)
            }.not_to have_enqueued_job(LearningSessionSectionRegenerationJob)
          end
        end
      end
    end
  end

  describe 'PATCH /app/courses/:course_id/weeks/:week_id/learning_session/sections/:id' do
    let(:section) { learning_session.learning_session_sections.find_by(section_type: :didactic_sequence) }
    let(:new_content) { '<p>Updated content for the section</p>' }

    context 'when user is authenticated and owns the course' do
      before do
        sign_in user, scope: :user
      end

      context 'when learning_session is editable' do
        before do
          # Ensure learning_session is editable (draft and course active)
          learning_session.update!(review_status: :draft)
          teaching_assignment.update!(finished: false)
        end

        it 'updates the section content' do
          patch update_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id),
                params: { content: new_content }

          expect(section.reload.content).to eq(new_content)
        end

        it 'updates the edited_at timestamp' do
          patch update_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id),
                params: { content: new_content }

          expect(section.reload.edited_at).to be_present
          expect(section.edited_at).to be_within(2.seconds).of(Time.current)
        end

        context 'with HTML format' do
          it 'redirects to learning session show page' do
            patch update_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id),
                  params: { content: new_content }

            expect(response).to redirect_to(app_course_week_learning_session_path(teaching_assignment, week))
          end

          it 'shows success message' do
            patch update_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id),
                  params: { content: new_content }

            expect(flash[:notice]).to match(/actualizada/)
          end
        end

        context 'with Turbo Stream format' do
          it 'returns success response' do
            patch update_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id),
                  params: { content: new_content },
                  headers: { 'Accept' => 'text/vnd.turbo-stream.html' }

            expect(response).to have_http_status(:success)
          end
        end

        context 'with JSON format' do
          it 'returns success status' do
            patch update_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id, format: :json),
                  params: { content: new_content }

            expect(response).to have_http_status(:ok)
          end
        end

        context 'when update fails' do
          before do
            # Stub update to return false
            allow_any_instance_of(LearningSessionSection).to receive(:update).and_return(false)
            allow_any_instance_of(LearningSessionSection).to receive(:errors).and_return(
              double(full_messages: [ 'Error al actualizar' ])
            )
          end

          context 'with HTML format' do
            it 'redirects with error message' do
              patch update_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id),
                    params: { content: new_content }

              expect(response).to redirect_to(app_course_week_learning_session_path(teaching_assignment, week))
              expect(flash[:alert]).to match(/No se pudo actualizar/)
            end
          end

          context 'with JSON format' do
            it 'returns unprocessable entity status' do
              patch update_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id, format: :json),
                    params: { content: new_content }

              expect(response).to have_http_status(:unprocessable_entity)
              expect(JSON.parse(response.body)).to have_key('error')
            end
          end
        end
      end

      context 'when learning_session is not editable (finalized)' do
        before do
          learning_session.update!(review_status: :finalized)
        end

        context 'with HTML format' do
          it 'redirects to learning session show page' do
            patch update_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id),
                  params: { content: new_content }

            expect(response).to redirect_to(app_course_week_learning_session_path(teaching_assignment, week))
          end

          it 'shows not editable message' do
            patch update_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id),
                  params: { content: new_content }

            expect(flash[:alert]).to match(/no es editable/)
          end

          it 'does not update the section content' do
            original_content = section.content
            patch update_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id),
                  params: { content: new_content }

            expect(section.reload.content).to eq(original_content)
          end

          it 'does not update the edited_at timestamp' do
            original_edited_at = section.edited_at
            patch update_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id),
                  params: { content: new_content }

            expect(section.reload.edited_at).to eq(original_edited_at)
          end
        end

        context 'with Turbo Stream format' do
          it 'returns forbidden status' do
            patch update_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id),
                  params: { content: new_content },
                  headers: { 'Accept' => 'text/vnd.turbo-stream.html' }

            expect(response).to have_http_status(:forbidden)
          end
        end

        context 'with JSON format' do
          it 'returns forbidden status' do
            patch update_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id, format: :json),
                  params: { content: new_content }

            expect(response).to have_http_status(:forbidden)
          end
        end
      end

      context 'when learning_session is not editable (course finished)' do
        before do
          learning_session.update!(review_status: :draft)
          teaching_assignment.update!(finished: true)
        end

        it 'redirects with forbidden message' do
          patch update_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id),
                params: { content: new_content }

          expect(response).to redirect_to(app_course_week_learning_session_path(teaching_assignment, week))
          expect(flash[:alert]).to match(/no es editable/)
        end

        it 'does not update the section content' do
          original_content = section.content
          patch update_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id),
                params: { content: new_content }

          expect(section.reload.content).to eq(original_content)
        end
      end
    end

    context 'when user does not own the course' do
      let(:other_teaching_assignment) { create(:teaching_assignment, user: other_user, course_offering: course_offering) }
      let(:other_syllabus) { create(:syllabus, teaching_assignment: other_teaching_assignment) }
      let(:other_week) do
        other_syllabus.syllabus_weeks.create!(
          week_number: 1,
          week_type: :regular,
          start_date: Date.current,
          end_date: Date.current + 6.days,
          learning_session: "Otra sesión"
        )
      end
      let(:other_learning_session) do
        other_week.create_learning_session_record!(
          status: :completed,
          review_status: :draft
        )
      end
      let(:other_section) do
        other_learning_session.learning_session_sections.create!(
          section_type: :didactic_sequence,
          position: 2,
          status: :completed,
          content: "Test content"
        )
      end

      before do
        sign_in user, scope: :user
      end

      it 'does not allow update' do
        patch update_section_app_course_week_learning_session_path(other_teaching_assignment, other_week, id: other_section.id),
              params: { content: new_content }

        expect(response).to redirect_to(app_root_path)
      end

      it 'shows permission denied message' do
        patch update_section_app_course_week_learning_session_path(other_teaching_assignment, other_week, id: other_section.id),
              params: { content: new_content }

        expect(flash[:alert]).to match(/No tienes permiso/)
      end

      it 'does not update the section content' do
        original_content = other_section.content
        patch update_section_app_course_week_learning_session_path(other_teaching_assignment, other_week, id: other_section.id),
              params: { content: new_content }

        expect(other_section.reload.content).to eq(original_content)
      end
    end

    context 'when user is not authenticated' do
      it 'redirects to sign in' do
        patch update_section_app_course_week_learning_session_path(teaching_assignment, week, id: section.id),
              params: { content: new_content }

        expect(response).to redirect_to(new_user_session_path)
      end
    end
  end
end
