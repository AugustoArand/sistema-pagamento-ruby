module Api
  module V1
    class AppointmentsController < ApplicationController
      # If you use Devise + devise-jwt, enable authentication here
      # before_action :authenticate_user!

      def create
        service = Service.find(params[:service_id]) if params[:service_id]
        start_at = Time.parse(params[:start_at]).utc
        end_at = start_at + (service&.duration_minutes || 60).minutes

        Appointment.transaction do
          appointment = Appointment.create!(
            user: current_user,
            service: service,
            start_at: start_at,
            end_at: end_at,
            timezone: params[:timezone],
            status: 'pending_payment'
          )

          amount_cents = (service&.price_cents || params[:amount_cents].to_i)
          idempotency = "appointment-#{appointment.id}-create"

          result = PaymentService::StripeService.new(
            user: current_user,
            appointment: appointment,
            amount_cents: amount_cents
          ).create_payment_intent(idempotency_key: idempotency)

          render json: { appointment: appointment, payment: { id: result[:payment].id, client_secret: result[:client_secret] } }, status: :created
        end
      rescue ActiveRecord::RecordInvalid => e
        render json: { errors: e.record.errors.full_messages }, status: :unprocessable_entity
      end

      def index
        render json: Appointment.all
      end

      def show
        apt = Appointment.find(params[:id])
        render json: apt
      end
    end
  end
end
