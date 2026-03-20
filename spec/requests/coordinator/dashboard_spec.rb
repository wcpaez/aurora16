# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Coordinator::Dashboard', type: :request do
  describe 'GET /coordinator' do
    context 'when user is a coordinator' do
      let(:coordinator) { create(:user, role: :coordinator) }

      before do
        sign_in coordinator, scope: :user
      end

      it 'returns success response' do
        get coordinator_root_path
        expect(response).to have_http_status(:success)
      end

      it 'displays coordinator dashboard content' do
        get coordinator_root_path
        expect(response.body).to include('Programa Académico')
      end

      it 'uses coordinator layout' do
        get coordinator_root_path
        expect(response.body).to include('coordinator')
      end
    end

    context 'when user is a profesor' do
      let(:profesor) { create(:user, role: :profesor) }

      before do
        sign_in profesor, scope: :user
      end

      it 'redirects to app_root_path' do
        get coordinator_root_path
        expect(response).to redirect_to(app_root_path)
      end

      it 'displays error message' do
        get coordinator_root_path
        expect(flash[:error]).to eq('No tienes permisos para acceder a esta sección.')
      end

      it 'logs unauthorized access attempt' do
        expect(Rails.logger).to receive(:warn) do |log_data|
          parsed = JSON.parse(log_data)
          expect(parsed["event"]).to eq("unauthorized_coordinator_access")
          expect(parsed["user_id"]).to eq(profesor.id)
          expect(parsed["user_email"]).to eq(profesor.email)
          expect(parsed["user_role"]).to eq("profesor")
        end
        get coordinator_root_path
      end
    end

    context 'when user is an admin' do
      let(:admin) { create(:user, :admin) }

      before do
        sign_in admin, scope: :user
      end

      it 'redirects to admin_root_path' do
        get coordinator_root_path
        expect(response).to redirect_to(admin_root_path)
      end

      it 'displays error message' do
        get coordinator_root_path
        expect(flash[:error]).to eq('No tienes permisos para acceder a esta sección.')
      end

      it 'logs unauthorized access attempt' do
        expect(Rails.logger).to receive(:warn) do |log_data|
          parsed = JSON.parse(log_data)
          expect(parsed["event"]).to eq("unauthorized_coordinator_access")
          expect(parsed["user_id"]).to eq(admin.id)
          expect(parsed["user_email"]).to eq(admin.email)
          expect(parsed["user_role"]).to eq("admin")
        end
        get coordinator_root_path
      end
    end

    context 'when user is not authenticated' do
      it 'redirects to sign in page' do
        get coordinator_root_path
        expect(response).to redirect_to(new_user_session_path)
      end

      it 'does not log unauthorized access' do
        expect(Rails.logger).not_to receive(:warn)
        get coordinator_root_path
      end
    end
  end

  describe 'authorization logging' do
    let(:profesor) { create(:user, role: :profesor) }

    before do
      sign_in profesor, scope: :user
    end

    it 'logs complete unauthorized access information' do
      expect(Rails.logger).to receive(:warn) do |log_data|
        parsed = JSON.parse(log_data)
        expect(parsed["event"]).to eq("unauthorized_coordinator_access")
        expect(parsed["user_id"]).to eq(profesor.id)
        expect(parsed["user_email"]).to eq(profesor.email)
        expect(parsed["user_role"]).to eq("profesor")
        expect(parsed["attempted_path"]).to eq(coordinator_root_path)
        expect(parsed["timestamp"]).to be_present
      end

      get coordinator_root_path
    end
  end

  describe 'role-based redirection' do
    context 'when coordinator role is verified' do
      let(:coordinator) { create(:user, role: :coordinator, admin: false) }

      before do
        sign_in coordinator, scope: :user
      end

      it 'allows access without redirection' do
        get coordinator_root_path
        expect(response).not_to be_redirect
        expect(response).to have_http_status(:success)
      end
    end

    context 'when admin flag overrides role' do
      let(:admin_with_coordinator_role) { create(:user, admin: true) }

      before do
        sign_in admin_with_coordinator_role, scope: :user
      end

      it 'redirects admin to admin dashboard regardless of role attribute' do
        get coordinator_root_path
        expect(response).to redirect_to(admin_root_path)
      end
    end
  end

  describe 'academic program visualization' do
    context 'when coordinator has an assigned academic program' do
      let(:organization) { create(:organization) }
      let(:academic_program) { create(:academic_program, :with_coordinator, organization: organization) }
      let(:coordinator) { academic_program.coordinator }

      before do
        sign_in coordinator, scope: :user
      end

      it 'displays the program name in the view' do
        get coordinator_root_path
        expect(response.body).to include(academic_program.name)
      end

      it 'displays the program code if available' do
        get coordinator_root_path
        expect(response.body).to include(academic_program.code)
      end

      it 'displays the organization name' do
        get coordinator_root_path
        expect(response.body).to include(organization.name)
      end

      it 'returns success without errors' do
        get coordinator_root_path
        expect(response).to have_http_status(:success)
      end

      it 'does not display the placeholder message' do
        get coordinator_root_path
        expect(response.body).not_to include('No tienes un programa académico asignado')
      end
    end

    context 'when coordinator does not have an assigned academic program' do
      let(:coordinator) { create(:user, role: :coordinator) }

      before do
        sign_in coordinator, scope: :user
      end

      it 'displays the placeholder message' do
        get coordinator_root_path
        expect(response.body).to include('No tienes un programa académico asignado')
      end

      it 'returns success without errors' do
        get coordinator_root_path
        expect(response).to have_http_status(:success)
      end

      it 'displays the placeholder heading' do
        get coordinator_root_path
        expect(response.body).to include('Programa Académico')
      end

      it 'does not attempt to display program details' do
        get coordinator_root_path
        expect(response).to have_http_status(:success)
        # Verify no nil errors occur
        expect(response.body).not_to include('undefined method')
      end
    end
  end
end
