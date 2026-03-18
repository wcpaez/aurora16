# frozen_string_literal: true

module Admin
  class UsersController < BaseController
    before_action :set_user, only: [ :show, :edit, :update ]

    def index
      @users = User.order(created_at: :desc)
    end

    def show
    end

    def edit
    end

    def update
      if @user.update(user_params)
        flash[:success] = "Usuario actualizado exitosamente."
        redirect_to admin_user_path(@user)
      else
        flash.now[:error] = "No se pudo actualizar el usuario."
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def set_user
      @user = User.find(params[:id])
    end

    def user_params
      # Security: Separate regular attributes from sensitive attributes to prevent
      # unauthorized privilege escalation. Only admins can modify admin status,
      # course limits, and access expiration dates.
      regular_attributes = [ :first_name, :last_name ]
      sensitive_attributes = [ :admin, :role, :active_courses_limit, :access_expires_at ]

      if current_user.admin?
        params.require(:user).permit(regular_attributes + sensitive_attributes)
      else
        params.require(:user).permit(regular_attributes)
      end
    end
  end
end
