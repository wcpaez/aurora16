# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Admin::Users', type: :request do
  let(:admin) { create(:user, :admin) }

  before do
    sign_in admin, scope: :user
  end

  describe 'GET /admin/users' do
    context 'when viewing user roles in index' do
      let!(:coordinator_user) { create(:user, role: :coordinator) }
      let!(:profesor_user) { create(:user, role: :profesor) }
      let!(:admin_user) { create(:user, :admin) }

      it 'displays role information for all users' do
        get admin_users_path
        expect(response).to have_http_status(:success)
        expect(response.body).to include('Rol')
      end

      it 'shows coordinator badge for coordinator users' do
        get admin_users_path
        expect(response.body).to include('Coordinador')
      end

      it 'shows profesor badge for profesor users' do
        get admin_users_path
        expect(response.body).to include('Profesor')
      end

      it 'shows admin badge for admin users' do
        get admin_users_path
        expect(response.body).to include('Admin')
      end

      it 'displays role column in the table' do
        get admin_users_path
        expect(response.body).to include('uppercase tracking-wider">Rol</th>')
      end
    end
  end

  describe 'GET /admin/users/:id/edit' do
    context 'when editing a regular user' do
      let(:regular_user) { create(:user, role: :profesor) }

      it 'displays role selection field' do
        get edit_admin_user_path(regular_user)
        expect(response).to have_http_status(:success)
        expect(response.body).to include('role')
        expect(response.body).to include('Coordinador')
        expect(response.body).to include('Profesor')
      end

      it 'shows role help text' do
        get edit_admin_user_path(regular_user)
        expect(response.body).to include('Define el tipo de acceso del usuario')
      end

      it 'pre-selects current role' do
        coordinator = create(:user, role: :coordinator)
        get edit_admin_user_path(coordinator)
        expect(response.body).to include('selected')
      end
    end

    context 'when editing an admin user' do
      let(:admin_user) { create(:user, :admin) }

      it 'displays role selection field for admin users' do
        get edit_admin_user_path(admin_user)
        expect(response).to have_http_status(:success)
        # Role field is shown but admin flag takes precedence
        expect(response.body).to include('role')
      end
    end
  end

  describe 'PATCH /admin/users/:id' do
    context 'when changing role to coordinator' do
      let(:profesor_user) { create(:user, role: :profesor) }

      it 'updates user role to coordinator' do
        expect {
          patch admin_user_path(profesor_user), params: {
            user: { role: 'coordinator' }
          }
        }.to change { profesor_user.reload.role }.from('profesor').to('coordinator')
      end

      it 'redirects to user show page with success message' do
        patch admin_user_path(profesor_user), params: {
          user: { role: 'coordinator' }
        }
        expect(response).to redirect_to(admin_user_path(profesor_user))
        follow_redirect!
        expect(response.body).to include('Usuario actualizado exitosamente')
      end

      it 'persists the role change' do
        patch admin_user_path(profesor_user), params: {
          user: { role: 'coordinator' }
        }
        profesor_user.reload
        expect(profesor_user.role).to eq('coordinator')
        expect(profesor_user.coordinator?).to be true
      end
    end

    context 'when changing role to profesor' do
      let(:coordinator_user) { create(:user, role: :coordinator) }

      it 'updates user role to profesor' do
        expect {
          patch admin_user_path(coordinator_user), params: {
            user: { role: 'profesor' }
          }
        }.to change { coordinator_user.reload.role }.from('coordinator').to('profesor')
      end

      it 'redirects to user show page with success message' do
        patch admin_user_path(coordinator_user), params: {
          user: { role: 'profesor' }
        }
        expect(response).to redirect_to(admin_user_path(coordinator_user))
        follow_redirect!
        expect(response.body).to include('Usuario actualizado exitosamente')
      end

      it 'persists the role change' do
        patch admin_user_path(coordinator_user), params: {
          user: { role: 'profesor' }
        }
        coordinator_user.reload
        expect(coordinator_user.role).to eq('profesor')
        expect(coordinator_user.profesor?).to be true
      end
    end

    context 'when updating admin user role' do
      let(:admin_user) { create(:user, :admin) }

      it 'allows role attribute to be updated for admin users' do
        patch admin_user_path(admin_user), params: {
          user: { role: 'coordinator' }
        }
        admin_user.reload
        # Role attribute can be set for admin users
        expect(admin_user.role).to eq('coordinator')
        # display_role shows "Administrador" regardless of role attribute
        expect(admin_user.display_role).to eq('Administrador')
      end

      it 'display_role returns Administrador regardless of role value' do
        # Test with profesor role
        admin_user.update(role: :profesor)
        expect(admin_user.display_role).to eq('Administrador')

        # Test with coordinator role
        admin_user.update(role: :coordinator)
        expect(admin_user.display_role).to eq('Administrador')
      end
    end

    context 'when role changes persist correctly' do
      let(:user) { create(:user, role: :profesor) }

      it 'maintains role after multiple updates' do
        # Change to coordinator
        patch admin_user_path(user), params: {
          user: { role: 'coordinator' }
        }
        user.reload
        expect(user.role).to eq('coordinator')

        # Change back to profesor
        patch admin_user_path(user), params: {
          user: { role: 'profesor' }
        }
        user.reload
        expect(user.role).to eq('profesor')

        # Verify persistence
        reloaded_user = User.find(user.id)
        expect(reloaded_user.role).to eq('profesor')
      end

      it 'updates role along with other attributes' do
        patch admin_user_path(user), params: {
          user: {
            role: 'coordinator',
            first_name: 'Updated',
            last_name: 'Name',
            active_courses_limit: 5
          }
        }
        user.reload
        expect(user.role).to eq('coordinator')
        expect(user.first_name).to eq('Updated')
        expect(user.last_name).to eq('Name')
        expect(user.active_courses_limit).to eq(5)
      end
    end

    context 'when non-admin tries to update user' do
      let(:non_admin) { create(:user, role: :profesor) }
      let(:target_user) { create(:user, role: :profesor) }

      before do
        sign_out admin
        sign_in non_admin, scope: :user
      end

      it 'does not allow access to admin users controller' do
        patch admin_user_path(target_user), params: {
          user: { role: 'coordinator' }
        }
        expect(response).to redirect_to(root_path)
      end
    end
  end

  describe 'role management authorization' do
    context 'when admin manages roles' do
      let(:user) { create(:user, role: :profesor) }

      it 'allows admin to change any user role' do
        patch admin_user_path(user), params: {
          user: { role: 'coordinator' }
        }
        expect(response).to have_http_status(:redirect)
        expect(user.reload.role).to eq('coordinator')
      end

      it 'allows admin to view role information' do
        get admin_users_path
        expect(response).to have_http_status(:success)
        expect(response.body).to include('Rol')
      end
    end
  end

  describe 'role display consistency' do
    let!(:coordinator) { create(:user, role: :coordinator) }
    let!(:profesor) { create(:user, role: :profesor) }
    let!(:admin_user) { create(:user, :admin) }

    it 'displays consistent role information across index and edit views' do
      # Check index view
      get admin_users_path
      expect(response.body).to include('Coordinador')
      expect(response.body).to include('Profesor')
      expect(response.body).to include('Admin')

      # Check edit view for coordinator
      get edit_admin_user_path(coordinator)
      expect(response.body).to include('coordinator')

      # Check edit view for profesor
      get edit_admin_user_path(profesor)
      expect(response.body).to include('profesor')
    end
  end
end
