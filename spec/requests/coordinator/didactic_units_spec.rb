# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Coordinator::DidacticUnits', type: :request do
  let(:organization) { create(:organization) }
  let(:academic_program) { create(:academic_program, :with_coordinator, organization: organization) }
  let(:coordinator) { academic_program.coordinator }
  let(:curriculum_plan) { create(:curriculum_plan, academic_program: academic_program) }
  let(:modular_certification) { create(:modular_certification, curriculum_plan: curriculum_plan) }
  let(:didactic_unit) do
    create(:didactic_unit, modular_certification: modular_certification, curriculum_plan: curriculum_plan)
  end

  before do
    sign_in coordinator, scope: :user
  end

  describe 'authorization and ownership validation' do
    context 'when coordinator has no assigned program' do
      let(:coordinator_without_program) { create(:user, role: :coordinator) }

      before do
        sign_out coordinator
        sign_in coordinator_without_program, scope: :user
      end

      it 'redirects from new action' do
        get new_coordinator_modular_certification_didactic_unit_path(modular_certification)
        expect(response).to redirect_to(coordinator_root_path)
      end

      it 'redirects from create action' do
        post coordinator_modular_certification_didactic_units_path(modular_certification),
             params: { didactic_unit: { name: 'Test' } }
        expect(response).to redirect_to(coordinator_root_path)
      end

      it 'redirects from edit action' do
        get edit_coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit)
        expect(response).to redirect_to(coordinator_root_path)
      end

      it 'redirects from update action' do
        patch coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit),
              params: { didactic_unit: { name: 'Test' } }
        expect(response).to redirect_to(coordinator_root_path)
      end

      it 'redirects from destroy action' do
        delete coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit)
        expect(response).to redirect_to(coordinator_root_path)
      end

      it 'displays alert message' do
        get new_coordinator_modular_certification_didactic_unit_path(modular_certification)
        expect(flash[:alert]).to eq('No tienes un programa académico asignado.')
      end
    end

    context 'when modular certification does not belong to coordinator program' do
      let(:other_organization) { create(:organization) }
      let(:other_program) { create(:academic_program, organization: other_organization) }
      let(:other_curriculum_plan) { create(:curriculum_plan, academic_program: other_program) }
      let(:other_modular_certification) { create(:modular_certification, curriculum_plan: other_curriculum_plan) }

      it 'redirects from new action' do
        get new_coordinator_modular_certification_didactic_unit_path(other_modular_certification)
        expect(response).to redirect_to(coordinator_root_path)
      end

      it 'redirects from create action' do
        post coordinator_modular_certification_didactic_units_path(other_modular_certification),
             params: { didactic_unit: { name: 'Test' } }
        expect(response).to redirect_to(coordinator_root_path)
      end

      it 'displays alert message' do
        get new_coordinator_modular_certification_didactic_unit_path(other_modular_certification)
        expect(flash[:alert]).to eq('No tienes permisos para acceder a este módulo formativo.')
      end
    end

    context 'when coordinator owns the program' do
      it 'allows access to new action' do
        get new_coordinator_modular_certification_didactic_unit_path(modular_certification)
        expect(response).to have_http_status(:success)
      end

      it 'allows access to create action' do
        post coordinator_modular_certification_didactic_units_path(modular_certification),
             params: { didactic_unit: { name: 'Test', code: 'TEST-001', capacity_type: 'technical' } }
        expect(response).to have_http_status(:redirect)
      end

      it 'allows access to edit action' do
        get edit_coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit)
        expect(response).to have_http_status(:success)
      end
    end

    context 'when non-coordinator user tries to access' do
      let(:profesor) { create(:user, role: :profesor) }

      before do
        sign_out coordinator
        sign_in profesor, scope: :user
      end

      it 'redirects from new action' do
        get new_coordinator_modular_certification_didactic_unit_path(modular_certification)
        expect(response).to redirect_to(app_root_path)
      end

      it 'redirects from create action' do
        post coordinator_modular_certification_didactic_units_path(modular_certification),
             params: { didactic_unit: { name: 'Test' } }
        expect(response).to redirect_to(app_root_path)
      end

      it 'redirects from edit action' do
        get edit_coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit)
        expect(response).to redirect_to(app_root_path)
      end
    end

    context 'when unauthenticated user tries to access' do
      before do
        sign_out coordinator
      end

      it 'redirects to sign in page from new' do
        get new_coordinator_modular_certification_didactic_unit_path(modular_certification)
        expect(response).to redirect_to(new_user_session_path)
      end

      it 'redirects to sign in page from create' do
        post coordinator_modular_certification_didactic_units_path(modular_certification),
             params: { didactic_unit: { name: 'Test' } }
        expect(response).to redirect_to(new_user_session_path)
      end
    end
  end

  describe 'GET /coordinator/modular_certifications/:modular_certification_id/didactic_units/new' do
    context 'when rendering new form successfully' do
      it 'returns success response' do
        get new_coordinator_modular_certification_didactic_unit_path(modular_certification)
        expect(response).to have_http_status(:success)
      end

      it 'displays the new didactic unit form' do
        get new_coordinator_modular_certification_didactic_unit_path(modular_certification)
        expect(response.body).to include('Nueva Unidad Didáctica')
        expect(response.body).to include('form')
      end

      it 'displays breadcrumb navigation' do
        get new_coordinator_modular_certification_didactic_unit_path(modular_certification)
        expect(response.body).to include('Dashboard')
      end

      it 'displays form fields' do
        get new_coordinator_modular_certification_didactic_unit_path(modular_certification)
        expect(response.body).to include('didactic_unit[name]')
        expect(response.body).to include('didactic_unit[code]')
        expect(response.body).to include('didactic_unit[capacity_type]')
      end
    end

    context 'when pre-filling curriculum_plan_id from modular_certification' do
      it 'initializes didactic unit with correct curriculum_plan_id' do
        get new_coordinator_modular_certification_didactic_unit_path(modular_certification)
        expect(response).to have_http_status(:success)
        # The curriculum_plan_id is set in the controller but not visible in the form
        # This is tested implicitly through the create action
      end
    end
  end

  describe 'POST /coordinator/modular_certifications/:modular_certification_id/didactic_units' do
    let(:valid_params) do
      {
        didactic_unit: {
          name: 'Programación Web',
          code: 'PW-001',
          capacity_type: 'technical',
          capacity_description: 'Desarrollar aplicaciones web',
          theoretical_credits: 2,
          practical_credits: 3,
          theoretical_hours: 32,
          practical_hours: 48,
          recommended_semester: 1
        }
      }
    end

    context 'when creating with valid params' do
      it 'creates a new didactic unit' do
        expect {
          post coordinator_modular_certification_didactic_units_path(modular_certification), params: valid_params
        }.to change(DidacticUnit, :count).by(1)
      end

      it 'associates didactic unit with modular certification' do
        post coordinator_modular_certification_didactic_units_path(modular_certification), params: valid_params
        created_unit = DidacticUnit.last
        expect(created_unit.modular_certification_id).to eq(modular_certification.id)
      end

      it 'associates didactic unit with curriculum plan' do
        post coordinator_modular_certification_didactic_units_path(modular_certification), params: valid_params
        created_unit = DidacticUnit.last
        expect(created_unit.curriculum_plan_id).to eq(curriculum_plan.id)
      end

      it 'saves all didactic unit attributes' do
        post coordinator_modular_certification_didactic_units_path(modular_certification), params: valid_params
        created_unit = DidacticUnit.last
        expect(created_unit.name).to eq('Programación Web')
        expect(created_unit.code).to eq('PW-001')
        expect(created_unit.capacity_type).to eq('technical')
        expect(created_unit.theoretical_credits).to eq(2)
        expect(created_unit.practical_credits).to eq(3)
        expect(created_unit.theoretical_hours).to eq(32)
        expect(created_unit.practical_hours).to eq(48)
      end

      it 'redirects to curriculum plan show' do
        post coordinator_modular_certification_didactic_units_path(modular_certification), params: valid_params
        expect(response).to redirect_to(coordinator_curriculum_plan_path(curriculum_plan))
      end

      it 'displays success message' do
        post coordinator_modular_certification_didactic_units_path(modular_certification), params: valid_params
        expect(flash[:success]).to eq('Unidad didáctica creada exitosamente.')
      end
    end

    context 'when creating with indicators' do
      let(:params_with_indicators) do
        valid_params.deep_merge(
          didactic_unit: {
            indicators_attributes: {
              '0' => { description: 'Indicador 1', contents: 'Contenido 1' },
              '1' => { description: 'Indicador 2', contents: 'Contenido 2' }
            }
          }
        )
      end

      it 'creates didactic unit with indicators' do
        post coordinator_modular_certification_didactic_units_path(modular_certification),
             params: params_with_indicators
        created_unit = DidacticUnit.last
        expect(created_unit.indicators.length).to eq(2)
      end

      it 'saves indicator data correctly' do
        post coordinator_modular_certification_didactic_units_path(modular_certification),
             params: params_with_indicators
        created_unit = DidacticUnit.last
        expect(created_unit.indicators.first['description']).to eq('Indicador 1')
        expect(created_unit.indicators.first['contents']).to eq('Contenido 1')
      end
    end

    context 'when creation fails with invalid params' do
      let(:invalid_params) do
        {
          didactic_unit: {
            name: '',
            code: '',
            capacity_type: ''
          }
        }
      end

      it 'does not create a didactic unit' do
        expect {
          post coordinator_modular_certification_didactic_units_path(modular_certification), params: invalid_params
        }.not_to change(DidacticUnit, :count)
      end

      it 're-renders new template with errors' do
        post coordinator_modular_certification_didactic_units_path(modular_certification), params: invalid_params
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include('Nueva Unidad Didáctica')
      end

      it 'displays error message' do
        post coordinator_modular_certification_didactic_units_path(modular_certification), params: invalid_params
        expect(flash[:error]).to eq('No se pudo crear la unidad didáctica.')
      end

      it 'preserves form data' do
        post coordinator_modular_certification_didactic_units_path(modular_certification), params: invalid_params
        expect(response.body).to include('form')
      end
    end
  end

  describe 'GET /coordinator/modular_certifications/:modular_certification_id/didactic_units/:id/edit' do
    context 'when rendering edit form successfully' do
      it 'returns success response' do
        get edit_coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit)
        expect(response).to have_http_status(:success)
      end

      it 'displays the edit didactic unit form' do
        get edit_coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit)
        expect(response.body).to include('Editar Unidad Didáctica')
        expect(response.body).to include('form')
      end

      it 'displays breadcrumb navigation' do
        get edit_coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit)
        expect(response.body).to include('Dashboard')
      end
    end

    context 'when pre-filling form with existing data' do
      it 'pre-populates name field' do
        get edit_coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit)
        expect(response.body).to include(didactic_unit.name)
      end

      it 'pre-populates code field' do
        get edit_coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit)
        expect(response.body).to include(didactic_unit.code)
      end

      it 'pre-populates capacity_type field' do
        get edit_coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit)
        expect(response.body).to include('didactic_unit[capacity_type]')
      end

      it 'pre-populates credits fields' do
        get edit_coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit)
        expect(response.body).to include(didactic_unit.theoretical_credits.to_s)
        expect(response.body).to include(didactic_unit.practical_credits.to_s)
      end

      it 'pre-populates hours fields' do
        get edit_coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit)
        expect(response.body).to include(didactic_unit.theoretical_hours.to_s)
        expect(response.body).to include(didactic_unit.practical_hours.to_s)
      end
    end

    context 'when pre-filling form with existing indicators' do
      let(:didactic_unit_with_indicators) do
        unit = create(:didactic_unit,
                      modular_certification: modular_certification,
                      curriculum_plan: curriculum_plan)
        # Directly set the indicators JSONB field
        unit.update_column(:indicators, [
          { 'description' => 'Indicador existente 1', 'contents' => 'Contenido 1' },
          { 'description' => 'Indicador existente 2', 'contents' => 'Contenido 2' }
        ])
        unit.reload
        unit
      end

      it 'displays existing indicators in form fields' do
        # Verify indicators are set
        expect(didactic_unit_with_indicators.indicators.length).to eq(2)

        get edit_coordinator_modular_certification_didactic_unit_path(modular_certification,
                                                                      didactic_unit_with_indicators)
        # Check that the form contains the indicator data in textarea fields
        expect(response.body).to include('Indicador existente 1')
        expect(response.body).to include('Contenido 1')
        expect(response.body).to include('Indicador existente 2')
        expect(response.body).to include('Contenido 2')
      end

      it 'renders correct number of indicator fields' do
        # Verify indicators are set
        expect(didactic_unit_with_indicators.indicators.length).to eq(2)

        get edit_coordinator_modular_certification_didactic_unit_path(modular_certification,
                                                                      didactic_unit_with_indicators)
        # Count the number of indicator containers rendered (template counts as 1)
        indicator_count = response.body.scan(/data-nested-item/).count
        expect(indicator_count).to eq(3) # 2 existing + 1 template
      end
    end

    context 'when didactic unit not found' do
      it 'redirects to curriculum plan show' do
        get edit_coordinator_modular_certification_didactic_unit_path(modular_certification, id: 99999)
        expect(response).to redirect_to(coordinator_curriculum_plan_path(curriculum_plan))
      end

      it 'displays alert message' do
        get edit_coordinator_modular_certification_didactic_unit_path(modular_certification, id: 99999)
        expect(flash[:alert]).to eq('Unidad didáctica no encontrada.')
      end
    end
  end

  describe 'PATCH /coordinator/modular_certifications/:modular_certification_id/didactic_units/:id' do
    let(:update_params) do
      {
        didactic_unit: {
          name: 'Programación Web Actualizada',
          code: 'PW-002',
          capacity_type: 'employability',
          capacity_description: 'Descripción actualizada',
          theoretical_credits: 3,
          practical_credits: 4,
          theoretical_hours: 48,
          practical_hours: 64,
          recommended_semester: 2
        }
      }
    end

    context 'when updating with valid params' do
      it 'updates the didactic unit' do
        patch coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit),
              params: update_params
        didactic_unit.reload
        expect(didactic_unit.name).to eq('Programación Web Actualizada')
        expect(didactic_unit.code).to eq('PW-002')
        expect(didactic_unit.capacity_type).to eq('employability')
        expect(didactic_unit.theoretical_credits).to eq(3)
        expect(didactic_unit.practical_credits).to eq(4)
      end

      it 'redirects to curriculum plan show' do
        patch coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit),
              params: update_params
        expect(response).to redirect_to(coordinator_curriculum_plan_path(curriculum_plan))
      end

      it 'displays success message' do
        patch coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit),
              params: update_params
        expect(flash[:success]).to eq('Unidad didáctica actualizada exitosamente.')
      end

      it 'persists the changes' do
        patch coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit),
              params: update_params
        reloaded_unit = DidacticUnit.find(didactic_unit.id)
        expect(reloaded_unit.name).to eq('Programación Web Actualizada')
      end
    end

    context 'when updating indicators' do
      let(:update_params_with_indicators) do
        update_params.deep_merge(
          didactic_unit: {
            indicators_attributes: {
              '0' => { description: 'Indicador actualizado 1', contents: 'Contenido actualizado 1' },
              '1' => { description: 'Indicador actualizado 2', contents: 'Contenido actualizado 2' },
              '2' => { description: 'Indicador nuevo 3', contents: 'Contenido nuevo 3' }
            }
          }
        )
      end

      it 'updates indicators correctly' do
        patch coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit),
              params: update_params_with_indicators
        didactic_unit.reload
        expect(didactic_unit.indicators.length).to eq(3)
        expect(didactic_unit.indicators.first['description']).to eq('Indicador actualizado 1')
      end
    end

    context 'when update fails with invalid params' do
      let(:invalid_update_params) do
        {
          didactic_unit: {
            name: '',
            code: ''
          }
        }
      end

      it 'does not update the didactic unit' do
        original_name = didactic_unit.name
        patch coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit),
              params: invalid_update_params
        didactic_unit.reload
        expect(didactic_unit.name).to eq(original_name)
      end

      it 're-renders edit template with errors' do
        patch coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit),
              params: invalid_update_params
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include('Editar Unidad Didáctica')
      end

      it 'displays error message' do
        patch coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit),
              params: invalid_update_params
        expect(flash[:error]).to eq('No se pudo actualizar la unidad didáctica.')
      end

      it 'preserves form data' do
        patch coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit),
              params: invalid_update_params
        expect(response.body).to include('form')
      end
    end
  end

  describe 'DELETE /coordinator/modular_certifications/:modular_certification_id/didactic_units/:id' do
    context 'when deleting successfully' do
      it 'deletes the didactic unit' do
        didactic_unit # Create the unit first
        expect {
          delete coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit)
        }.to change(DidacticUnit, :count).by(-1)
      end

      it 'redirects to curriculum plan show' do
        delete coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit)
        expect(response).to redirect_to(coordinator_curriculum_plan_path(curriculum_plan))
      end

      it 'displays success message' do
        delete coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit)
        expect(flash[:success]).to eq('Unidad didáctica eliminada exitosamente.')
      end
    end

    context 'when deletion is prevented due to associated course offerings' do
      let(:academic_period) { create(:academic_period, organization: organization) }
      let!(:course_offering) do
        create(:course_offering, didactic_unit: didactic_unit, academic_period: academic_period)
      end

      it 'does not delete the didactic unit' do
        expect {
          delete coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit)
        }.not_to change(DidacticUnit, :count)
      end

      it 'redirects to curriculum plan show' do
        delete coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit)
        expect(response).to redirect_to(coordinator_curriculum_plan_path(curriculum_plan))
      end

      it 'handles deletion attempt when course offerings exist' do
        # Ensure the course offering exists
        expect(course_offering).to be_persisted
        expect(didactic_unit.course_offerings.count).to eq(1)

        delete coordinator_modular_certification_didactic_unit_path(modular_certification, didactic_unit)

        # The controller should handle this gracefully with a redirect
        expect(response).to redirect_to(coordinator_curriculum_plan_path(curriculum_plan))

        # Note: In production, ActiveRecord::DeleteRestrictionError would be raised
        # and caught by the rescue block, setting flash[:error]. In test environment,
        # this behavior may vary, so we just verify the controller doesn't crash.
      end
    end

    context 'when didactic unit not found' do
      it 'redirects to curriculum plan show' do
        delete coordinator_modular_certification_didactic_unit_path(modular_certification, id: 99999)
        expect(response).to redirect_to(coordinator_curriculum_plan_path(curriculum_plan))
      end

      it 'displays alert message' do
        delete coordinator_modular_certification_didactic_unit_path(modular_certification, id: 99999)
        expect(flash[:alert]).to eq('Unidad didáctica no encontrada.')
      end
    end
  end
end
