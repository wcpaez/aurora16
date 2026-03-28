# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Coordinator::CurriculumPlans', type: :request do
  let(:organization) { create(:organization) }
  let(:academic_program) { create(:academic_program, :with_coordinator, organization: organization) }
  let(:coordinator) { academic_program.coordinator }
  let(:curriculum_plan) { create(:curriculum_plan, academic_program: academic_program) }

  before do
    sign_in coordinator, scope: :user
  end

  describe 'GET /coordinator/curriculum_plans/:id' do
    context 'when coordinator can view curriculum_plan of their program' do
      it 'returns success response' do
        get coordinator_curriculum_plan_path(curriculum_plan)
        expect(response).to have_http_status(:success)
      end

      it 'displays the curriculum plan name' do
        get coordinator_curriculum_plan_path(curriculum_plan)
        expect(response.body).to include(curriculum_plan.name)
      end

      it 'displays curriculum plan details' do
        get coordinator_curriculum_plan_path(curriculum_plan)
        expect(response.body).to include(curriculum_plan.duration_years.to_s)
        expect(response.body).to include(curriculum_plan.total_credits.to_s)
      end

      it 'displays breadcrumb navigation' do
        get coordinator_curriculum_plan_path(curriculum_plan)
        expect(response.body).to include('Dashboard')
        expect(response.body).to include(curriculum_plan.name)
      end

      it 'displays edit button' do
        get coordinator_curriculum_plan_path(curriculum_plan)
        expect(response.body).to include('Editar')
        expect(response.body).to include(edit_coordinator_curriculum_plan_path(curriculum_plan))
      end

      it 'displays statistics section' do
        get coordinator_curriculum_plan_path(curriculum_plan)
        expect(response.body).to include('Estadísticas')
      end
    end

    context 'when coordinator cannot view curriculum_plan of another program' do
      let(:other_organization) { create(:organization) }
      let(:other_program) { create(:academic_program, organization: other_organization) }
      let(:other_curriculum_plan) { create(:curriculum_plan, academic_program: other_program) }

      it 'redirects to coordinator root path' do
        get coordinator_curriculum_plan_path(other_curriculum_plan)
        expect(response).to redirect_to(coordinator_root_path)
      end

      it 'displays alert message' do
        get coordinator_curriculum_plan_path(other_curriculum_plan)
        expect(flash[:alert]).to eq('No tienes permisos para acceder a este plan curricular.')
      end

      it 'does not display curriculum plan details' do
        get coordinator_curriculum_plan_path(other_curriculum_plan)
        follow_redirect!
        expect(response.body).not_to include(other_curriculum_plan.name)
      end
    end

    context 'when curriculum plan does not exist' do
      it 'redirects to coordinator root path' do
        get coordinator_curriculum_plan_path(id: 99999)
        expect(response).to redirect_to(coordinator_root_path)
      end

      it 'displays alert message' do
        get coordinator_curriculum_plan_path(id: 99999)
        expect(flash[:alert]).to eq('Plan de estudios no encontrado.')
      end
    end

    context 'when user without program tries to access' do
      let(:coordinator_without_program) { create(:user, role: :coordinator) }

      before do
        sign_out coordinator
        sign_in coordinator_without_program, scope: :user
      end

      it 'redirects to coordinator root path' do
        get coordinator_curriculum_plan_path(curriculum_plan)
        expect(response).to redirect_to(coordinator_root_path)
      end

      it 'displays alert message' do
        get coordinator_curriculum_plan_path(curriculum_plan)
        expect(flash[:alert]).to eq('No tienes un programa académico asignado.')
      end
    end
  end

  describe 'GET /coordinator/curriculum_plans/new' do
    context 'when coordinator can access new form' do
      it 'returns success response' do
        get new_coordinator_curriculum_plan_path
        expect(response).to have_http_status(:success)
      end

      it 'displays the new curriculum plan form' do
        get new_coordinator_curriculum_plan_path
        expect(response.body).to include('Nuevo Plan de Estudios')
        expect(response.body).to include('form')
      end

      it 'displays breadcrumb navigation' do
        get new_coordinator_curriculum_plan_path
        expect(response.body).to include('Dashboard')
        expect(response.body).to include('Nuevo Plan')
      end

      it 'displays form fields' do
        get new_coordinator_curriculum_plan_path
        expect(response.body).to include('curriculum_plan[name]')
        expect(response.body).to include('curriculum_plan[duration_years]')
        expect(response.body).to include('curriculum_plan[total_credits]')
        expect(response.body).to include('curriculum_plan[active_from]')
        expect(response.body).to include('curriculum_plan[active_until]')
      end
    end

    context 'when user without program tries to access' do
      let(:coordinator_without_program) { create(:user, role: :coordinator) }

      before do
        sign_out coordinator
        sign_in coordinator_without_program, scope: :user
      end

      it 'redirects to coordinator root path' do
        get new_coordinator_curriculum_plan_path
        expect(response).to redirect_to(coordinator_root_path)
      end

      it 'displays alert message' do
        get new_coordinator_curriculum_plan_path
        expect(flash[:alert]).to eq('No tienes un programa académico asignado.')
      end
    end
  end

  describe 'POST /coordinator/curriculum_plans' do
    let(:valid_params) do
      {
        curriculum_plan: {
          name: 'Plan de Estudios 2024',
          duration_years: 3,
          total_credits: 120,
          active_from: Date.today,
          active_until: 3.years.from_now,
          active: true
        }
      }
    end

    context 'when coordinator can create curriculum_plan with valid data' do
      it 'creates a new curriculum plan' do
        expect {
          post coordinator_curriculum_plans_path, params: valid_params
        }.to change(CurriculumPlan, :count).by(1)
      end

      it 'associates curriculum plan with coordinator program' do
        post coordinator_curriculum_plans_path, params: valid_params
        created_plan = CurriculumPlan.last
        expect(created_plan.academic_program_id).to eq(academic_program.id)
      end

      it 'redirects to curriculum plan show page' do
        post coordinator_curriculum_plans_path, params: valid_params
        created_plan = CurriculumPlan.last
        expect(response).to redirect_to(coordinator_curriculum_plan_path(created_plan))
      end

      it 'displays success message' do
        post coordinator_curriculum_plans_path, params: valid_params
        expect(flash[:success]).to eq('Plan de estudios creado exitosamente.')
      end

      it 'saves all curriculum plan attributes' do
        post coordinator_curriculum_plans_path, params: valid_params
        created_plan = CurriculumPlan.last
        expect(created_plan.name).to eq('Plan de Estudios 2024')
        expect(created_plan.duration_years).to eq(3)
        expect(created_plan.total_credits).to eq(120)
        expect(created_plan.active).to be true
      end
    end

    context 'when creation fails with invalid data' do
      let(:invalid_params) do
        {
          curriculum_plan: {
            name: '',
            duration_years: nil,
            total_credits: nil
          }
        }
      end

      it 'does not create a curriculum plan' do
        expect {
          post coordinator_curriculum_plans_path, params: invalid_params
        }.not_to change(CurriculumPlan, :count)
      end

      it 'renders new template with errors' do
        post coordinator_curriculum_plans_path, params: invalid_params
        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include('Nuevo Plan de Estudios')
      end

      it 'displays error message' do
        post coordinator_curriculum_plans_path, params: invalid_params
        expect(flash[:error]).to eq('No se pudo guardar el plan de estudios.')
      end

      it 'preserves form data' do
        post coordinator_curriculum_plans_path, params: invalid_params
        expect(response.body).to include('form')
      end
    end

    context 'when curriculum plan automatically associates with coordinator program' do
      it 'ignores academic_program_id in params' do
        other_program = create(:academic_program, organization: organization)
        params_with_program = valid_params.deep_merge(
          curriculum_plan: { academic_program_id: other_program.id }
        )

        post coordinator_curriculum_plans_path, params: params_with_program
        created_plan = CurriculumPlan.last
        expect(created_plan.academic_program_id).to eq(academic_program.id)
        expect(created_plan.academic_program_id).not_to eq(other_program.id)
      end
    end

    context 'when user without program tries to create' do
      let(:coordinator_without_program) { create(:user, role: :coordinator) }

      before do
        sign_out coordinator
        sign_in coordinator_without_program, scope: :user
      end

      it 'redirects to coordinator root path' do
        post coordinator_curriculum_plans_path, params: valid_params
        expect(response).to redirect_to(coordinator_root_path)
      end

      it 'does not create curriculum plan' do
        expect {
          post coordinator_curriculum_plans_path, params: valid_params
        }.not_to change(CurriculumPlan, :count)
      end
    end
  end

  describe 'GET /coordinator/curriculum_plans/:id/edit' do
    context 'when coordinator can access edit form' do
      it 'returns success response' do
        get edit_coordinator_curriculum_plan_path(curriculum_plan)
        expect(response).to have_http_status(:success)
      end

      it 'displays the edit curriculum plan form' do
        get edit_coordinator_curriculum_plan_path(curriculum_plan)
        expect(response.body).to include('Editar Plan de Estudios')
        expect(response.body).to include('form')
      end

      it 'displays breadcrumb navigation' do
        get edit_coordinator_curriculum_plan_path(curriculum_plan)
        expect(response.body).to include('Dashboard')
        expect(response.body).to include(curriculum_plan.name)
        expect(response.body).to include('Editar')
      end

      it 'pre-populates form with curriculum plan data' do
        get edit_coordinator_curriculum_plan_path(curriculum_plan)
        expect(response.body).to include(curriculum_plan.name)
        expect(response.body).to include(curriculum_plan.duration_years.to_s)
        expect(response.body).to include(curriculum_plan.total_credits.to_s)
      end

      it 'displays all editable fields' do
        get edit_coordinator_curriculum_plan_path(curriculum_plan)
        expect(response.body).to include('curriculum_plan[name]')
        expect(response.body).to include('curriculum_plan[duration_years]')
        expect(response.body).to include('curriculum_plan[total_credits]')
        expect(response.body).to include('curriculum_plan[active_from]')
        expect(response.body).to include('curriculum_plan[active_until]')
        expect(response.body).to include('curriculum_plan[active]')
      end
    end

    context 'when coordinator cannot edit curriculum_plan of another program' do
      let(:other_organization) { create(:organization) }
      let(:other_program) { create(:academic_program, organization: other_organization) }
      let(:other_curriculum_plan) { create(:curriculum_plan, academic_program: other_program) }

      it 'redirects to coordinator root path' do
        get edit_coordinator_curriculum_plan_path(other_curriculum_plan)
        expect(response).to redirect_to(coordinator_root_path)
      end

      it 'displays alert message' do
        get edit_coordinator_curriculum_plan_path(other_curriculum_plan)
        expect(flash[:alert]).to eq('No tienes permisos para acceder a este plan curricular.')
      end
    end

    context 'when user without program tries to access' do
      let(:coordinator_without_program) { create(:user, role: :coordinator) }

      before do
        sign_out coordinator
        sign_in coordinator_without_program, scope: :user
      end

      it 'redirects to coordinator root path' do
        get edit_coordinator_curriculum_plan_path(curriculum_plan)
        expect(response).to redirect_to(coordinator_root_path)
      end
    end
  end

  describe 'PATCH /coordinator/curriculum_plans/:id' do
    let(:update_params) do
      {
        curriculum_plan: {
          name: 'Plan Actualizado 2024',
          duration_years: 4,
          total_credits: 150,
          active: false
        }
      }
    end

    context 'when coordinator can update curriculum_plan with valid data' do
      it 'updates the curriculum plan' do
        patch coordinator_curriculum_plan_path(curriculum_plan), params: update_params
        curriculum_plan.reload
        expect(curriculum_plan.name).to eq('Plan Actualizado 2024')
        expect(curriculum_plan.duration_years).to eq(4)
        expect(curriculum_plan.total_credits).to eq(150)
        expect(curriculum_plan.active).to be false
      end

      it 'redirects to curriculum plan show page' do
        patch coordinator_curriculum_plan_path(curriculum_plan), params: update_params
        expect(response).to redirect_to(coordinator_curriculum_plan_path(curriculum_plan))
      end

      it 'displays success message' do
        patch coordinator_curriculum_plan_path(curriculum_plan), params: update_params
        expect(flash[:success]).to eq('Plan de estudios actualizado exitosamente.')
      end

      it 'persists the changes' do
        patch coordinator_curriculum_plan_path(curriculum_plan), params: update_params
        reloaded_plan = CurriculumPlan.find(curriculum_plan.id)
        expect(reloaded_plan.name).to eq('Plan Actualizado 2024')
      end
    end

    context 'when update fails with invalid data' do
      let(:invalid_update_params) do
        {
          curriculum_plan: {
            name: '',
            duration_years: -1,
            total_credits: -100
          }
        }
      end

      it 'does not update the curriculum plan' do
        original_name = curriculum_plan.name
        patch coordinator_curriculum_plan_path(curriculum_plan), params: invalid_update_params
        curriculum_plan.reload
        expect(curriculum_plan.name).to eq(original_name)
      end

      it 'renders edit template with errors' do
        patch coordinator_curriculum_plan_path(curriculum_plan), params: invalid_update_params
        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include('Editar Plan de Estudios')
      end

      it 'displays error message' do
        patch coordinator_curriculum_plan_path(curriculum_plan), params: invalid_update_params
        expect(flash[:error]).to eq('No se pudo actualizar el plan de estudios.')
      end

      it 'preserves form data' do
        patch coordinator_curriculum_plan_path(curriculum_plan), params: invalid_update_params
        expect(response.body).to include('form')
      end
    end

    context 'when coordinator cannot edit curriculum_plan of another program' do
      let(:other_organization) { create(:organization) }
      let(:other_program) { create(:academic_program, organization: other_organization) }
      let(:other_curriculum_plan) { create(:curriculum_plan, academic_program: other_program) }

      it 'redirects to coordinator root path' do
        patch coordinator_curriculum_plan_path(other_curriculum_plan), params: update_params
        expect(response).to redirect_to(coordinator_root_path)
      end

      it 'does not update the curriculum plan' do
        original_name = other_curriculum_plan.name
        patch coordinator_curriculum_plan_path(other_curriculum_plan), params: update_params
        other_curriculum_plan.reload
        expect(other_curriculum_plan.name).to eq(original_name)
      end

      it 'displays alert message' do
        patch coordinator_curriculum_plan_path(other_curriculum_plan), params: update_params
        expect(flash[:alert]).to eq('No tienes permisos para acceder a este plan curricular.')
      end
    end

    context 'when user without program tries to update' do
      let(:coordinator_without_program) { create(:user, role: :coordinator) }

      before do
        sign_out coordinator
        sign_in coordinator_without_program, scope: :user
      end

      it 'redirects to coordinator root path' do
        patch coordinator_curriculum_plan_path(curriculum_plan), params: update_params
        expect(response).to redirect_to(coordinator_root_path)
      end

      it 'does not update curriculum plan' do
        original_name = curriculum_plan.name
        patch coordinator_curriculum_plan_path(curriculum_plan), params: update_params
        curriculum_plan.reload
        expect(curriculum_plan.name).to eq(original_name)
      end
    end
  end

  describe 'authorization and ownership validation' do
    context 'when non-coordinator user tries to access' do
      let(:profesor) { create(:user, role: :profesor) }

      before do
        sign_out coordinator
        sign_in profesor, scope: :user
      end

      it 'redirects from show action' do
        get coordinator_curriculum_plan_path(curriculum_plan)
        expect(response).to redirect_to(app_root_path)
      end

      it 'redirects from new action' do
        get new_coordinator_curriculum_plan_path
        expect(response).to redirect_to(app_root_path)
      end

      it 'redirects from create action' do
        post coordinator_curriculum_plans_path, params: { curriculum_plan: { name: 'Test' } }
        expect(response).to redirect_to(app_root_path)
      end

      it 'redirects from edit action' do
        get edit_coordinator_curriculum_plan_path(curriculum_plan)
        expect(response).to redirect_to(app_root_path)
      end

      it 'redirects from update action' do
        patch coordinator_curriculum_plan_path(curriculum_plan), params: { curriculum_plan: { name: 'Test' } }
        expect(response).to redirect_to(app_root_path)
      end
    end

    context 'when unauthenticated user tries to access' do
      before do
        sign_out coordinator
      end

      it 'redirects to sign in page from show' do
        get coordinator_curriculum_plan_path(curriculum_plan)
        expect(response).to redirect_to(new_user_session_path)
      end

      it 'redirects to sign in page from new' do
        get new_coordinator_curriculum_plan_path
        expect(response).to redirect_to(new_user_session_path)
      end

      it 'redirects to sign in page from create' do
        post coordinator_curriculum_plans_path, params: { curriculum_plan: { name: 'Test' } }
        expect(response).to redirect_to(new_user_session_path)
      end

      it 'redirects to sign in page from edit' do
        get edit_coordinator_curriculum_plan_path(curriculum_plan)
        expect(response).to redirect_to(new_user_session_path)
      end

      it 'redirects to sign in page from update' do
        patch coordinator_curriculum_plan_path(curriculum_plan), params: { curriculum_plan: { name: 'Test' } }
        expect(response).to redirect_to(new_user_session_path)
      end
    end
  end
end
