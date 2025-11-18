require 'rails_helper'

RSpec.describe 'Appointments API', type: :request do
  let(:user) { create(:user) }
  let(:service) { create(:service) }

  before do
    @token, = Warden::JWTAuth::UserEncoder.new.call(user, :user, nil)
  end

  it 'creates appointment and returns client_secret' do
    # Mock Stripe::PaymentIntent.create
    mock_intent = double('intent', id: 'pi_123', client_secret: 'cs_test_abc', to_hash: {})
    allow(Stripe::PaymentIntent).to receive(:create).and_return(mock_intent)

    post '/api/v1/appointments', params: { service_id: service.id, start_at: (Time.current + 1.day).iso8601 }, headers: { 'Authorization' => "Bearer #{@token}" }
    expect(response).to have_http_status(:created)
    json = JSON.parse(response.body)
    expect(json['payment']['client_secret']).to eq('cs_test_abc')
  end
end
