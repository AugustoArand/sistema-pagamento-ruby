module Api
  module V1
    class WebhooksController < ActionController::API

      def stripe
        payload = request.body.read
        sig_header = request.env['HTTP_STRIPE_SIGNATURE']
        endpoint_secret = ENV['STRIPE_WEBHOOK_SECRET']

        begin
          event = Stripe::Webhook.construct_event(payload, sig_header, endpoint_secret)
        rescue JSON::ParserError
          return head :bad_request
        rescue Stripe::SignatureVerificationError
          return head :bad_request
        end

        # idempotency check
        if WebhookEvent.exists?(provider: 'stripe', provider_event_id: event.id)
          return head :ok
        end

        WebhookEvent.create!(provider: 'stripe', provider_event_id: event.id, payload: event.to_hash)

        case event.type
        when 'payment_intent.succeeded'
          handle_payment_intent_succeeded(event.data.object)
        when 'payment_intent.payment_failed'
          handle_payment_failed(event.data.object)
        end

        head :ok
      end

      private

      def handle_payment_intent_succeeded(intent)
        payment = Payment.find_by(provider: 'stripe', provider_payment_id: intent.id)
        return unless payment

        Payment.transaction do
          payment.update!(status: 'succeeded', raw_payload: intent.to_hash)
          if payment.appointment&.pending_payment?
            payment.appointment.update!(status: 'confirmed')
            AppointmentMailer.with(appointment: payment.appointment).confirmed_email.deliver_later
          end
        end
      end

      def handle_payment_failed(intent)
        payment = Payment.find_by(provider: 'stripe', provider_payment_id: intent.id)
        return unless payment
        payment.update!(status: 'failed', raw_payload: intent.to_hash)
      end
    end
  end
end
