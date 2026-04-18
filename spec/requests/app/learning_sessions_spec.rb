# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'App::LearningSessions', type: :request do
  let(:user) { create(:user) }
  let(:organization) { create(:organization) }
  let(:academic_program) { create(:academic_program, organization: organization) }
  let(:curriculum_plan) { create(:curriculum_plan, academic_program: academic_program) }
  let(:modular_certification) { create(:modular_certification, curriculum_plan: curriculum_plan) }
  let(:didactic_unit) { create(:didactic_unit, modular_certification: modular_certification, curriculum_plan: curriculum_plan) }
  let(:academic_period) { create(:academic_period, organization: organization, status: :active) }
  let(:course_offering) { create(:course_offering, academic_period: academic_period, didactic_unit: didactic_unit) }
  let(:teaching_assignment) { create(:teaching_assignment, user: user, course_offering: course_offering) }
  let(:syllabus) { create(:syllabus, teaching_assignment: teaching_assignment, review_status: :draft) }
  let(:syllabus_week) { syllabus.syllabus_weeks.first }

  before do
    sign_in user, scope: :user
  end

  describe 'GET /app/courses/:course_id/weeks/:week_id/learning_session' do
    context 'when learning_session does not exist' do
      it 'creates a new learning_session' do
        expect {
          get app_course_week_learning_session_path(teaching_assignment, syllabus_week)
        }.to change(LearningSession, :count).by(1)
      end

      it 'sets learning_session status to generating' do
        get app_course_week_learning_session_path(teaching_assignment, syllabus_week)
        learning_session = syllabus_week.reload.learning_session
        expect(learning_session.status).to eq('generating')
      end

      it 'creates section placeholders' do
        get app_course_week_learning_session_path(teaching_assignment, syllabus_week)
        learning_session = syllabus_week.reload.learning_session
        expect(learning_session.learning_session_sections.count).to eq(6)
      end

      it 'enqueues LearningSessionGenerationJob' do
        expect {
          get app_course_week_learning_session_path(teaching_assignment, syllabus_week)
        }.to have_enqueued_job(LearningSessionGenerationJob)
      end

      it 'returns success response' do
        get app_course_week_learning_session_path(teaching_assignment, syllabus_week)
        expect(response).to have_http_status(:success)
      end
    end

    context 'when learning_session already exists' do
      let!(:learning_session) { create(:learning_session, syllabus_week: syllabus_week, status: :completed) }

      before do
        # Create sections for the existing learning session
        LearningSessionGeneratorService::SECTIONS.each do |config|
          create(:learning_session_section,
                 learning_session: learning_session,
                 section_type: config[:type],
                 position: config[:position],
                 status: :completed)
        end
      end

      it 'does not create a new learning_session' do
        expect {
          get app_course_week_learning_session_path(teaching_assignment, syllabus_week)
        }.not_to change(LearningSession, :count)
      end

      it 'does not enqueue LearningSessionGenerationJob' do
        expect {
          get app_course_week_learning_session_path(teaching_assignment, syllabus_week)
        }.not_to have_enqueued_job(LearningSessionGenerationJob)
      end

      it 'returns success response' do
        get app_course_week_learning_session_path(teaching_assignment, syllabus_week)
        expect(response).to have_http_status(:success)
      end

      it 'displays the learning session sections' do
        get app_course_week_learning_session_path(teaching_assignment, syllabus_week)
        expect(response.body).to include('Sesión de Aprendizaje')
      end
    end

    context 'when user does not own the teaching assignment' do
      let(:other_user) { create(:user) }
      let(:other_teaching_assignment) { create(:teaching_assignment, user: other_user, course_offering: course_offering) }
      let(:other_syllabus) { create(:syllabus, teaching_assignment: other_teaching_assignment) }
      let(:other_week) { other_syllabus.syllabus_weeks.first }

      it 'redirects to courses index' do
        get app_course_week_learning_session_path(other_teaching_assignment, other_week)
        expect(response).to redirect_to(app_courses_path)
      end

      it 'shows not found alert' do
        get app_course_week_learning_session_path(other_teaching_assignment, other_week)
        follow_redirect!
        expect(response.body).to include('no encontrado')
      end
    end

    context 'when week does not exist' do
      it 'redirects to courses index' do
        get app_course_week_learning_session_path(teaching_assignment, 99999)
        expect(response).to redirect_to(app_courses_path)
      end
    end

    context 'when user is not authenticated' do
      before do
        sign_out user
      end

      it 'redirects to sign in' do
        get app_course_week_learning_session_path(teaching_assignment, syllabus_week)
        expect(response).to redirect_to(new_user_session_path)
      end
    end
  end

  describe 'POST /app/courses/:course_id/weeks/:week_id/learning_session/regenerate' do
    let!(:learning_session) { create(:learning_session, syllabus_week: syllabus_week, status: :completed) }
    let!(:section) do
      create(:learning_session_section,
             learning_session: learning_session,
             section_type: :general_info,
             position: 1,
             status: :completed,
             content: 'Original content')
    end

    context 'when learning_session is editable' do
      it 'resets learning_session status to generating' do
        post regenerate_app_course_week_learning_session_path(teaching_assignment, syllabus_week)
        expect(learning_session.reload.status).to eq('generating')
      end

      it 'resets completed_at to nil' do
        post regenerate_app_course_week_learning_session_path(teaching_assignment, syllabus_week)
        expect(learning_session.reload.completed_at).to be_nil
      end

      it 'resets all sections to pending' do
        post regenerate_app_course_week_learning_session_path(teaching_assignment, syllabus_week)
        expect(section.reload.status).to eq('pending')
        expect(section.content).to be_nil
      end

      it 'enqueues LearningSessionGenerationJob' do
        expect {
          post regenerate_app_course_week_learning_session_path(teaching_assignment, syllabus_week)
        }.to have_enqueued_job(LearningSessionGenerationJob).with(learning_session.id)
      end

      it 'redirects to learning session show' do
        post regenerate_app_course_week_learning_session_path(teaching_assignment, syllabus_week)
        expect(response).to redirect_to(app_course_week_learning_session_path(teaching_assignment, syllabus_week))
      end
    end

    context 'when learning_session is not editable (syllabus finalized)' do
      before do
        syllabus.update!(review_status: :finalized)
      end

      it 'does not reset learning_session status' do
        post regenerate_app_course_week_learning_session_path(teaching_assignment, syllabus_week)
        expect(learning_session.reload.status).to eq('completed')
      end

      it 'does not enqueue LearningSessionGenerationJob' do
        expect {
          post regenerate_app_course_week_learning_session_path(teaching_assignment, syllabus_week)
        }.not_to have_enqueued_job(LearningSessionGenerationJob)
      end

      it 'redirects back with alert' do
        post regenerate_app_course_week_learning_session_path(teaching_assignment, syllabus_week)
        expect(response).to redirect_to(app_course_week_learning_session_path(teaching_assignment, syllabus_week))
        follow_redirect!
        expect(response.body).to include('no puede ser editada')
      end
    end

    context 'when learning_session is not editable (course finished)' do
      before do
        teaching_assignment.update!(finished: true)
      end

      it 'does not reset learning_session status' do
        post regenerate_app_course_week_learning_session_path(teaching_assignment, syllabus_week)
        expect(learning_session.reload.status).to eq('completed')
      end

      it 'redirects back with alert' do
        post regenerate_app_course_week_learning_session_path(teaching_assignment, syllabus_week)
        expect(response).to redirect_to(app_course_week_learning_session_path(teaching_assignment, syllabus_week))
      end
    end
  end

  describe 'POST /app/courses/:course_id/weeks/:week_id/learning_session/sections/:id/regenerate' do
    let!(:learning_session) { create(:learning_session, syllabus_week: syllabus_week, status: :completed) }
    let!(:section) do
      create(:learning_session_section,
             learning_session: learning_session,
             section_type: :general_info,
             position: 1,
             status: :completed,
             content: 'Original content')
    end

    context 'when learning_session is editable' do
      it 'updates section status to generating' do
        post regenerate_section_app_course_week_learning_session_path(teaching_assignment, syllabus_week, section)
        expect(section.reload.status).to eq('generating')
      end

      it 'enqueues LearningSessionSectionRegenerationJob' do
        expect {
          post regenerate_section_app_course_week_learning_session_path(teaching_assignment, syllabus_week, section)
        }.to have_enqueued_job(LearningSessionSectionRegenerationJob).with(section.id, nil)
      end

      it 'redirects to learning session show' do
        post regenerate_section_app_course_week_learning_session_path(teaching_assignment, syllabus_week, section)
        expect(response).to redirect_to(app_course_week_learning_session_path(teaching_assignment, syllabus_week))
      end

      context 'with user_context parameter' do
        let(:user_context) { 'Por favor, incluye más ejemplos prácticos' }

        it 'passes user_context to the job' do
          expect {
            post regenerate_section_app_course_week_learning_session_path(teaching_assignment, syllabus_week, section),
                 params: { user_context: user_context }
          }.to have_enqueued_job(LearningSessionSectionRegenerationJob).with(section.id, user_context)
        end

        it 'updates section status to generating' do
          post regenerate_section_app_course_week_learning_session_path(teaching_assignment, syllabus_week, section),
               params: { user_context: user_context }
          expect(section.reload.status).to eq('generating')
        end
      end
    end

    context 'when learning_session is not editable (syllabus finalized)' do
      before do
        syllabus.update!(review_status: :finalized)
      end

      it 'does not update section status' do
        post regenerate_section_app_course_week_learning_session_path(teaching_assignment, syllabus_week, section)
        expect(section.reload.status).to eq('completed')
      end

      it 'does not enqueue LearningSessionSectionRegenerationJob' do
        expect {
          post regenerate_section_app_course_week_learning_session_path(teaching_assignment, syllabus_week, section)
        }.not_to have_enqueued_job(LearningSessionSectionRegenerationJob)
      end

      it 'redirects back with alert' do
        post regenerate_section_app_course_week_learning_session_path(teaching_assignment, syllabus_week, section)
        expect(response).to redirect_to(app_course_week_learning_session_path(teaching_assignment, syllabus_week))
        follow_redirect!
        expect(response.body).to include('no puede ser editada')
      end
    end

    context 'when learning_session is not editable (course finished)' do
      before do
        teaching_assignment.update!(finished: true)
      end

      it 'does not update section status' do
        post regenerate_section_app_course_week_learning_session_path(teaching_assignment, syllabus_week, section)
        expect(section.reload.status).to eq('completed')
      end

      it 'does not enqueue LearningSessionSectionRegenerationJob' do
        expect {
          post regenerate_section_app_course_week_learning_session_path(teaching_assignment, syllabus_week, section)
        }.not_to have_enqueued_job(LearningSessionSectionRegenerationJob)
      end
    end
  end
end
