require 'rails_helper'

RSpec.describe 'Webhooks', type: :request do
  let(:user) { create(:user) }
  let(:appointment) { create(:appointment, user: user) }
  let(:payment) { create(:payment, appointment: appointment, provider_payment_id: 'pi_abc', status: 'pending') }

  it 'handles payment_intent.succeeded and marks appointment confirmed' do
    payment # create payment

    event = double('event', id: 'evt_1', type: 'payment_intent.succeeded', data: double(object: double(id: 'pi_abc', to_hash: {})))
    allow(Stripe::Webhook).to receive(:construct_event).and_return(event)

    post '/api/v1/webhooks/stripe', params: '{}', headers: { 'HTTP_STRIPE_SIGNATURE' => 't=' }

    expect(response).to have_http_status(:ok)
    expect(payment.reload.status).to eq('succeeded')
    expect(appointment.reload.status).to eq('confirmed')
  end
end
