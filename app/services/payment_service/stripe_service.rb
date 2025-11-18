module PaymentService
  class StripeService
    def initialize(user:, appointment:, amount_cents:, currency: 'brl')
      @user = user
      @appointment = appointment
      @amount_cents = amount_cents
      @currency = currency
    end

    def create_payment_intent(idempotency_key: nil)
      params = {
        amount: @amount_cents,
        currency: @currency,
        metadata: {
          appointment_id: @appointment&.id,
          user_id: @user&.id
        }
      }

      headers = {}
      headers['Idempotency-Key'] = idempotency_key if idempotency_key.present?

      intent = Stripe::PaymentIntent.create(params, headers)

      payment = Payment.create!(
        appointment: @appointment,
        user: @user,
        provider: 'stripe',
        provider_payment_id: intent.id,
        amount_cents: @amount_cents,
        currency: @currency,
        status: 'pending',
        raw_payload: intent.to_hash,
        idempotency_key: idempotency_key
      )

      { payment: payment, client_secret: intent.client_secret }
    end
  end
end
