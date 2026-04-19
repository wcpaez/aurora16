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
        expect(sections.map(&:position)).to eq([1, 2, 3, 4])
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
end
