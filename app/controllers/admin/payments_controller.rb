# frozen_string_literal: true

module Admin
  class PaymentsController < BaseController
    before_action :set_user
    before_action :set_payment, only: [ :edit, :update, :destroy ]

    def index
      @payments = @user.payments.recent
    end

    def new
      @payment = @user.payments.build(payment_date: Date.current)
    end

    def create
      @payment = @user.payments.build(payment_params)

      if @payment.save
        flash[:success] = "Pago registrado exitosamente."
        redirect_to admin_user_payments_path(@user)
      else
        flash.now[:error] = "No se pudo registrar el pago."
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @payment.update(payment_params)
        flash[:success] = "Pago actualizado exitosamente."
        redirect_to admin_user_payments_path(@user)
      else
        flash.now[:error] = "No se pudo actualizar el pago."
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @payment.destroy
      flash[:success] = "Pago eliminado exitosamente."
      redirect_to admin_user_payments_path(@user)
    end

    private

    def set_user
      @user = User.find(params[:user_id])
    end

    def set_payment
      @payment = @user.payments.find(params[:id])
    end

    def payment_params
      params.require(:payment).permit(:amount, :payment_method, :payment_date, :notes)
    end
  end
end
