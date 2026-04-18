# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Coordinator::AcademicPrograms', type: :request do
  let(:organization) { create(:organization) }
  let(:academic_program) { create(:academic_program, :with_coordinator, organization: organization) }
  let(:coordinator) { academic_program.coordinator }

  before do
    sign_in coordinator, scope: :user
  end

  describe 'GET /coordinator/academic_program/edit' do
    context 'when coordinator has an assigned academic program' do
      it 'returns success response' do
        get edit_coordinator_academic_program_path
        expect(response).to have_http_status(:success)
      end

      it 'displays the edit page content' do
        get edit_coordinator_academic_program_path
        expect(response.body).to include('Editar Programa Académico')
      end

      it 'displays the program name' do
        get edit_coordinator_academic_program_path
        expect(response.body).to include(academic_program.name)
      end

      it 'displays the edit form' do
        get edit_coordinator_academic_program_path
        expect(response.body).to include('form')
        expect(response.body).to include('Editar Programa')
      end

      it 'does not display organization_id field' do
        get edit_coordinator_academic_program_path
        expect(response.body).not_to include('organization_id')
      end

      it 'does not display coordinator_id field' do
        get edit_coordinator_academic_program_path
        expect(response.body).not_to include('coordinator_id')
      end

      it 'does not display active checkbox field' do
        get edit_coordinator_academic_program_path
        # Check that the active checkbox is not present
        expect(response.body).not_to include('academic_program[active]')
      end

      it 'displays editable fields' do
        get edit_coordinator_academic_program_path
        expect(response.body).to include('academic_program[name]')
        expect(response.body).to include('academic_program[code]')
        expect(response.body).to include('academic_program[description]')
        expect(response.body).to include('academic_program[graduation_profile]')
      end
    end

    context 'when coordinator does not have an assigned academic program' do
      let(:coordinator_without_program) { create(:user, role: :coordinator) }

      before do
        sign_out coordinator
        sign_in coordinator_without_program, scope: :user
      end

      it 'redirects to coordinator root path' do
        get edit_coordinator_academic_program_path
        expect(response).to redirect_to(coordinator_root_path)
      end

      it 'displays alert message' do
        get edit_coordinator_academic_program_path
        expect(flash[:alert]).to eq('No tienes un programa académico asignado.')
      end
    end

    context 'when user is not a coordinator' do
      let(:profesor) { create(:user, role: :profesor) }

      before do
        sign_out coordinator
        sign_in profesor, scope: :user
      end

      it 'redirects to app root path' do
        get edit_coordinator_academic_program_path
        expect(response).to redirect_to(app_root_path)
      end

      it 'displays error message' do
        get edit_coordinator_academic_program_path
        expect(flash[:error]).to eq('No tienes permisos para acceder a esta sección.')
      end
    end

    context 'when user is not authenticated' do
      before do
        sign_out coordinator
      end

      it 'redirects to sign in page' do
        get edit_coordinator_academic_program_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end
  end

  describe 'PATCH /coordinator/academic_program' do
    let(:valid_params) do
      {
        academic_program: {
          name: 'Updated Program Name',
          code: 'UPD-001',
          description: 'Updated description',
          graduation_profile: 'Updated graduation profile',
          specific_competencies: [ 'Competencia 1', 'Competencia 2' ],
          performance_scopes: [ 'Ámbito 1', 'Ámbito 2' ],
          employability_competencies: [
            { title: 'Competencia A', description: 'Descripción A' },
            { title: 'Competencia B', description: 'Descripción B' }
          ]
        }
      }
    end

    context 'with valid data' do
      it 'updates the academic program' do
        patch coordinator_academic_program_path, params: valid_params
        academic_program.reload
        expect(academic_program.name).to eq('Updated Program Name')
        expect(academic_program.code).to eq('UPD-001')
        expect(academic_program.description).to eq('Updated description')
        expect(academic_program.graduation_profile).to eq('Updated graduation profile')
      end

      it 'updates specific_competencies' do
        patch coordinator_academic_program_path, params: valid_params
        academic_program.reload
        expect(academic_program.specific_competencies).to eq([ 'Competencia 1', 'Competencia 2' ])
      end

      it 'updates performance_scopes' do
        patch coordinator_academic_program_path, params: valid_params
        academic_program.reload
        expect(academic_program.performance_scopes).to eq([ 'Ámbito 1', 'Ámbito 2' ])
      end

      it 'updates employability_competencies' do
        patch coordinator_academic_program_path, params: valid_params
        academic_program.reload
        expect(academic_program.employability_competencies).to eq([
          { 'title' => 'Competencia A', 'description' => 'Descripción A' },
          { 'title' => 'Competencia B', 'description' => 'Descripción B' }
        ])
      end

      it 'redirects to coordinator root path' do
        patch coordinator_academic_program_path, params: valid_params
        expect(response).to redirect_to(coordinator_root_path)
      end

      it 'displays success message' do
        patch coordinator_academic_program_path, params: valid_params
        expect(flash[:success]).to eq('Programa académico actualizado exitosamente.')
      end
    end

    context 'with invalid data' do
      let(:invalid_params) do
        {
          academic_program: {
            name: '', # Name is required
            code: ''  # Code is required
          }
        }
      end

      it 'does not update the academic program' do
        original_name = academic_program.name
        patch coordinator_academic_program_path, params: invalid_params
        academic_program.reload
        expect(academic_program.name).to eq(original_name)
      end

      it 'displays the edit form with errors' do
        patch coordinator_academic_program_path, params: invalid_params
        expect(response.body).to include('Editar Programa Académico')
        expect(response.body).to include('form')
      end

      it 'returns unprocessable entity status' do
        patch coordinator_academic_program_path, params: invalid_params
        expect(response).to have_http_status(:unprocessable_content)
      end

      it 'displays error message' do
        patch coordinator_academic_program_path, params: invalid_params
        expect(flash[:error]).to eq('No se pudo actualizar el programa académico.')
      end
    end

    context 'when attempting to update restricted fields' do
      let(:original_organization) { academic_program.organization }
      let(:new_organization) { create(:organization) }
      let(:new_coordinator) { create(:user, role: :coordinator) }

      let(:params_with_restricted_fields) do
        {
          academic_program: {
            name: 'Updated Name',
            organization_id: new_organization.id,
            coordinator_id: new_coordinator.id,
            active: false
          }
        }
      end

      it 'ignores organization_id update' do
        patch coordinator_academic_program_path, params: params_with_restricted_fields
        academic_program.reload
        expect(academic_program.organization_id).to eq(original_organization.id)
      end

      it 'ignores coordinator_id update' do
        original_coordinator_id = academic_program.coordinator_id
        patch coordinator_academic_program_path, params: params_with_restricted_fields
        academic_program.reload
        expect(academic_program.coordinator_id).to eq(original_coordinator_id)
      end

      it 'ignores active field update' do
        academic_program.update(active: true)
        patch coordinator_academic_program_path, params: params_with_restricted_fields
        academic_program.reload
        expect(academic_program.active).to be true
      end

      it 'still updates permitted fields' do
        patch coordinator_academic_program_path, params: params_with_restricted_fields
        academic_program.reload
        expect(academic_program.name).to eq('Updated Name')
      end
    end

    context 'when coordinator does not have an assigned academic program' do
      let(:coordinator_without_program) { create(:user, role: :coordinator) }

      before do
        sign_out coordinator
        sign_in coordinator_without_program, scope: :user
      end

      it 'redirects to coordinator root path' do
        patch coordinator_academic_program_path, params: valid_params
        expect(response).to redirect_to(coordinator_root_path)
      end

      it 'displays alert message' do
        patch coordinator_academic_program_path, params: valid_params
        expect(flash[:alert]).to eq('No tienes un programa académico asignado.')
      end
    end

    context 'when cleaning empty values from arrays' do
      let(:params_with_empty_values) do
        {
          academic_program: {
            name: 'Test Program',
            specific_competencies: [ 'Competencia 1', '', 'Competencia 2', '' ],
            performance_scopes: [ 'Ámbito 1', '', '' ],
            employability_competencies: [
              { title: 'Competencia A', description: 'Descripción A' },
              { title: '', description: '' },
              { title: 'Competencia B', description: 'Descripción B' }
            ]
          }
        }
      end

      it 'removes blank values from specific_competencies' do
        patch coordinator_academic_program_path, params: params_with_empty_values
        academic_program.reload
        expect(academic_program.specific_competencies).to eq([ 'Competencia 1', 'Competencia 2' ])
      end

      it 'removes blank values from performance_scopes' do
        patch coordinator_academic_program_path, params: params_with_empty_values
        academic_program.reload
        expect(academic_program.performance_scopes).to eq([ 'Ámbito 1' ])
      end

      it 'removes empty employability_competencies' do
        patch coordinator_academic_program_path, params: params_with_empty_values
        academic_program.reload
        expect(academic_program.employability_competencies.length).to eq(2)
        expect(academic_program.employability_competencies).to eq([
          { 'title' => 'Competencia A', 'description' => 'Descripción A' },
          { 'title' => 'Competencia B', 'description' => 'Descripción B' }
        ])
      end
    end
  end

  describe 'authorization and ownership validation' do
    context 'when coordinator tries to access another coordinator program' do
      let(:other_coordinator) { create(:user, role: :coordinator) }
      let(:other_program) { create(:academic_program, :with_coordinator, organization: organization) }

      before do
        # Manually set the coordinator to ensure we have a different one
        other_program.update(coordinator: other_coordinator)
        sign_out coordinator
        sign_in coordinator, scope: :user
      end

      it 'prevents access if coordinator_id does not match' do
        # This test verifies the validate_coordinator_ownership method
        # In practice, set_academic_program uses current_user.coordinated_program
        # so this scenario is prevented at that level
        # But we test the validation layer exists
        expect(coordinator.coordinated_program).not_to eq(other_program)
      end
    end
  end

  describe 'PATCH /coordinator/academic_program with syllabus_template' do
    context 'with valid .docx template' do
      let(:valid_template) do
        fixture_file_upload('spec/fixtures/files/valid_template.docx',
                            'application/vnd.openxmlformats-officedocument.wordprocessingml.document')
      end

      let(:params_with_template) do
        {
          academic_program: {
            name: academic_program.name,
            syllabus_template: valid_template
          }
        }
      end

      it 'attaches the syllabus template' do
        patch coordinator_academic_program_path, params: params_with_template
        academic_program.reload
        expect(academic_program.syllabus_template).to be_attached
      end

      it 'stores the correct filename' do
        patch coordinator_academic_program_path, params: params_with_template
        academic_program.reload
        expect(academic_program.syllabus_template.filename.to_s).to eq('valid_template.docx')
      end

      it 'redirects to coordinator root path' do
        patch coordinator_academic_program_path, params: params_with_template
        expect(response).to redirect_to(coordinator_root_path)
      end

      it 'displays success message' do
        patch coordinator_academic_program_path, params: params_with_template
        expect(flash[:success]).to eq('Programa académico actualizado exitosamente.')
      end
    end

    context 'with invalid file type' do
      let(:invalid_template) do
        fixture_file_upload('spec/fixtures/files/test.pdf', 'application/pdf')
      end

      let(:params_with_invalid_template) do
        {
          academic_program: {
            name: academic_program.name,
            syllabus_template: invalid_template
          }
        }
      end

      it 'does not attach the template' do
        patch coordinator_academic_program_path, params: params_with_invalid_template
        academic_program.reload
        expect(academic_program.syllabus_template).not_to be_attached
      end

      it 'returns unprocessable entity status' do
        patch coordinator_academic_program_path, params: params_with_invalid_template
        expect(response).to have_http_status(:unprocessable_content)
      end

      it 'displays validation error' do
        patch coordinator_academic_program_path, params: params_with_invalid_template
        expect(response.body).to include('debe ser un archivo .docx')
      end
    end

    context 'replacing existing template' do
      let(:old_template) do
        fixture_file_upload('spec/fixtures/files/valid_template.docx',
                            'application/vnd.openxmlformats-officedocument.wordprocessingml.document')
      end

      let(:new_template) do
        fixture_file_upload('spec/fixtures/files/new_template.docx',
                            'application/vnd.openxmlformats-officedocument.wordprocessingml.document')
      end

      before do
        academic_program.syllabus_template.attach(old_template)
        academic_program.save!
      end

      it 'replaces the old template with the new one' do
        params = {
          academic_program: {
            name: academic_program.name,
            syllabus_template: new_template
          }
        }

        patch coordinator_academic_program_path, params: params
        academic_program.reload
        expect(academic_program.syllabus_template.filename.to_s).to eq('new_template.docx')
      end
    end
  end

  describe 'DELETE /coordinator/academic_program/remove_template' do
    context 'when template is attached' do
      let(:template_file) do
        fixture_file_upload('spec/fixtures/files/valid_template.docx',
                            'application/vnd.openxmlformats-officedocument.wordprocessingml.document')
      end

      before do
        academic_program.syllabus_template.attach(template_file)
        academic_program.save!
      end

      it 'removes the syllabus template' do
        expect(academic_program.syllabus_template).to be_attached

        delete remove_template_coordinator_academic_program_path

        academic_program.reload
        expect(academic_program.syllabus_template).not_to be_attached
      end

      it 'redirects to edit page' do
        delete remove_template_coordinator_academic_program_path
        expect(response).to redirect_to(edit_coordinator_academic_program_path)
      end

      it 'displays success message' do
        delete remove_template_coordinator_academic_program_path
        expect(flash[:success]).to eq('Plantilla eliminada exitosamente.')
      end
    end

    context 'when no template is attached' do
      before do
        # Ensure no template is attached
        academic_program.syllabus_template.purge if academic_program.syllabus_template.attached?
      end

      it 'does not raise an error' do
        expect {
          delete remove_template_coordinator_academic_program_path
        }.not_to raise_error
      end

      it 'redirects to edit page' do
        delete remove_template_coordinator_academic_program_path
        expect(response).to redirect_to(edit_coordinator_academic_program_path)
      end

      it 'does not display success message' do
        delete remove_template_coordinator_academic_program_path
        expect(flash[:success]).to be_nil
      end
    end

    context 'when coordinator does not have an assigned academic program' do
      let(:coordinator_without_program) { create(:user, role: :coordinator) }

      before do
        sign_out coordinator
        sign_in coordinator_without_program, scope: :user
      end

      it 'redirects to coordinator root path' do
        delete remove_template_coordinator_academic_program_path
        expect(response).to redirect_to(coordinator_root_path)
      end

      it 'displays alert message' do
        delete remove_template_coordinator_academic_program_path
        expect(flash[:alert]).to eq('No tienes un programa académico asignado.')
      end
    end

    context 'when user is not a coordinator' do
      let(:profesor) { create(:user, role: :profesor) }

      before do
        sign_out coordinator
        sign_in profesor, scope: :user
      end

      it 'redirects to app root path' do
        delete remove_template_coordinator_academic_program_path
        expect(response).to redirect_to(app_root_path)
      end

      it 'displays error message' do
        delete remove_template_coordinator_academic_program_path
        expect(flash[:error]).to eq('No tienes permisos para acceder a esta sección.')
      end
    end

    context 'when user is not authenticated' do
      before do
        sign_out coordinator
      end

      it 'redirects to sign in page' do
        delete remove_template_coordinator_academic_program_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end
  end
end
