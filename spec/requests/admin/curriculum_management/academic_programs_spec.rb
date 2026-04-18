# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Admin::CurriculumManagement::AcademicPrograms', type: :request do
  let(:admin) { create(:user, :admin) }
  let(:organization) { create(:organization) }
  let(:coordinator) { create(:user, :coordinator) }

  before do
    sign_in admin, scope: :user
  end

  describe 'GET /admin/curriculum_management/academic_programs/:id' do
    context 'when program has coordinator assigned' do
      let(:academic_program) { create(:academic_program, organization: organization, coordinator: coordinator) }

      it 'displays coordinator information' do
        get admin_curriculum_management_academic_program_path(academic_program)

        expect(response).to have_http_status(:success)
        expect(response.body).to include('Coordinador Académico')
        expect(response.body).to include(coordinator.display_name)
        expect(response.body).to include(coordinator.email)
      end

      it 'shows coordinator name and email' do
        get admin_curriculum_management_academic_program_path(academic_program)

        expect(response.body).to include(coordinator.full_name || coordinator.display_name)
        expect(response.body).to include("mailto:#{coordinator.email}")
      end

      it 'displays change coordinator link' do
        get admin_curriculum_management_academic_program_path(academic_program)

        expect(response.body).to include('Cambiar coordinador')
        expect(response.body).to include(edit_admin_curriculum_management_academic_program_path(academic_program))
      end
    end

    context 'when program has no coordinator assigned' do
      let(:academic_program) { create(:academic_program, organization: organization, coordinator: nil) }

      it 'displays no coordinator message' do
        get admin_curriculum_management_academic_program_path(academic_program)

        expect(response).to have_http_status(:success)
        expect(response.body).to include('No hay coordinador asignado')
      end

      it 'displays assign coordinator link' do
        get admin_curriculum_management_academic_program_path(academic_program)

        expect(response.body).to include('Asignar coordinador')
        expect(response.body).to include(edit_admin_curriculum_management_academic_program_path(academic_program))
      end

      it 'shows user icon for empty state' do
        get admin_curriculum_management_academic_program_path(academic_program)

        # Check for SVG user icon in empty state
        expect(response.body).to include('M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z')
      end
    end
  end

  describe 'PATCH /admin/curriculum_management/academic_programs/:id' do
    let(:academic_program) { create(:academic_program, organization: organization) }

    context 'when assigning coordinator successfully' do
      it 'assigns coordinator to program' do
        patch admin_curriculum_management_academic_program_path(academic_program),
              params: { academic_program: { coordinator_id: coordinator.id } }

        expect(academic_program.reload.coordinator).to eq(coordinator)
      end

      it 'redirects to show page with success message' do
        patch admin_curriculum_management_academic_program_path(academic_program),
              params: { academic_program: { coordinator_id: coordinator.id } }

        expect(response).to redirect_to(admin_curriculum_management_academic_program_path(academic_program))
        follow_redirect!
        expect(response.body).to include('Programa académico actualizado exitosamente')
      end

      it 'persists the coordinator assignment' do
        patch admin_curriculum_management_academic_program_path(academic_program),
              params: { academic_program: { coordinator_id: coordinator.id } }

        reloaded_program = AcademicProgram.find(academic_program.id)
        expect(reloaded_program.coordinator_id).to eq(coordinator.id)
        expect(reloaded_program.has_coordinator?).to be true
      end
    end

    context 'when removing coordinator' do
      let(:academic_program_with_coordinator) do
        create(:academic_program, organization: organization, coordinator: coordinator)
      end

      it 'removes coordinator when blank value provided' do
        patch admin_curriculum_management_academic_program_path(academic_program_with_coordinator),
              params: { academic_program: { coordinator_id: '' } }

        expect(academic_program_with_coordinator.reload.coordinator).to be_nil
      end

      it 'removes coordinator when nil value provided' do
        patch admin_curriculum_management_academic_program_path(academic_program_with_coordinator),
              params: { academic_program: { coordinator_id: nil } }

        expect(academic_program_with_coordinator.reload.coordinator).to be_nil
      end

      it 'redirects with success message after removal' do
        patch admin_curriculum_management_academic_program_path(academic_program_with_coordinator),
              params: { academic_program: { coordinator_id: '' } }

        expect(response).to redirect_to(admin_curriculum_management_academic_program_path(academic_program_with_coordinator))
        follow_redirect!
        expect(response.body).to include('Programa académico actualizado exitosamente')
      end
    end

    context 'when coordinator already assigned to another program' do
      let!(:other_program) { create(:academic_program, organization: organization, coordinator: coordinator) }

      it 'rejects duplicate coordinator assignment' do
        patch admin_curriculum_management_academic_program_path(academic_program),
              params: { academic_program: { coordinator_id: coordinator.id } }

        expect(response).to have_http_status(:unprocessable_content)
      end

      it 'displays error message with conflicting program name' do
        patch admin_curriculum_management_academic_program_path(academic_program),
              params: { academic_program: { coordinator_id: coordinator.id } }

        expect(response.body).to include('ya está asignado')
        # Check for program name (may be HTML escaped)
        expect(response.body).to match(/#{Regexp.escape(other_program.name)}|#{Regexp.escape(CGI.escapeHTML(other_program.name))}/)
      end

      it 'does not change the program coordinator' do
        patch admin_curriculum_management_academic_program_path(academic_program),
              params: { academic_program: { coordinator_id: coordinator.id } }

        expect(academic_program.reload.coordinator).to be_nil
      end

      it 'displays form with error message' do
        patch admin_curriculum_management_academic_program_path(academic_program),
              params: { academic_program: { coordinator_id: coordinator.id } }

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include('ya está asignado al programa')
        expect(response.body).to include('Coordinador Académico')
      end
    end

    context 'when updating program with same coordinator' do
      let(:academic_program_with_coordinator) do
        create(:academic_program, organization: organization, coordinator: coordinator)
      end

      it 'allows updating other attributes without changing coordinator' do
        patch admin_curriculum_management_academic_program_path(academic_program_with_coordinator),
              params: {
                academic_program: {
                  name: 'Updated Program Name',
                  coordinator_id: coordinator.id
                }
              }

        expect(response).to have_http_status(:redirect)
        academic_program_with_coordinator.reload
        expect(academic_program_with_coordinator.name).to eq('Updated Program Name')
        expect(academic_program_with_coordinator.coordinator).to eq(coordinator)
      end
    end

    context 'when assigning non-coordinator user' do
      let(:profesor) { create(:user, :profesor) }

      it 'rejects assignment of user without coordinator role' do
        patch admin_curriculum_management_academic_program_path(academic_program),
              params: { academic_program: { coordinator_id: profesor.id } }

        expect(response).to have_http_status(:unprocessable_content)
      end

      it 'displays role validation error' do
        patch admin_curriculum_management_academic_program_path(academic_program),
              params: { academic_program: { coordinator_id: profesor.id } }

        expect(response.body).to include('debe ser un usuario con rol de coordinador')
      end
    end
  end

  describe 'coordinator assignment workflow' do
    let(:academic_program) { create(:academic_program, organization: organization) }
    let(:coordinator1) { create(:user, :coordinator, email: 'coord1@example.com') }
    let(:coordinator2) { create(:user, :coordinator, email: 'coord2@example.com') }

    it 'allows reassigning coordinator from one to another' do
      # Assign first coordinator
      patch admin_curriculum_management_academic_program_path(academic_program),
            params: { academic_program: { coordinator_id: coordinator1.id } }
      expect(academic_program.reload.coordinator).to eq(coordinator1)

      # Reassign to second coordinator
      patch admin_curriculum_management_academic_program_path(academic_program),
            params: { academic_program: { coordinator_id: coordinator2.id } }
      expect(academic_program.reload.coordinator).to eq(coordinator2)
    end

    it 'allows removing and reassigning coordinator' do
      # Assign coordinator
      academic_program.update(coordinator: coordinator1)

      # Remove coordinator
      patch admin_curriculum_management_academic_program_path(academic_program),
            params: { academic_program: { coordinator_id: '' } }
      expect(academic_program.reload.coordinator).to be_nil

      # Assign new coordinator
      patch admin_curriculum_management_academic_program_path(academic_program),
            params: { academic_program: { coordinator_id: coordinator2.id } }
      expect(academic_program.reload.coordinator).to eq(coordinator2)
    end
  end
end
