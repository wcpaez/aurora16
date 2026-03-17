# frozen_string_literal: true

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

      it 'shows limit reached message' do
        get new_app_course_path
        follow_redirect!
        expect(response.body).to include('límite')
      end
    end
  end

  describe 'GET /app/courses/:id' do
    let!(:teaching_assignment) { create(:teaching_assignment, user: user, course_offering: course_offering) }

    before do
      sign_in user, scope: :user
    end

    it 'returns success response' do
      get app_course_path(teaching_assignment)
      expect(response).to have_http_status(:success)
    end

    context 'when accessing another user course' do
      let(:other_user) { create(:user) }
      let!(:other_assignment) { create(:teaching_assignment, user: other_user, course_offering: course_offering) }

      it 'redirects to courses index' do
        get app_course_path(other_assignment)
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
