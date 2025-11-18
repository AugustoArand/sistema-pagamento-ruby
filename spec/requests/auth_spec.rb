require 'rails_helper'

RSpec.describe 'Authentication', type: :request do
  let(:user_attrs) { { email: 'new@example.com', password: 'password123', password_confirmation: 'password123', name: 'New' } }

  it 'registers a user and returns a token' do
    post '/users', params: { user: user_attrs }
    expect(response).to have_http_status(:created)
    json = JSON.parse(response.body)
    expect(json['token']).to be_present
    expect(json['user']['email']).to eq('new@example.com')
  end

  it 'signs in and returns a token' do
    user = create(:user, email: 'login@example.com', password: 'secret123')
    post '/users/sign_in', params: { user: { email: user.email, password: 'secret123' } }
    expect(response).to have_http_status(:ok)
    json = JSON.parse(response.body)
    expect(json['token']).to be_present
  end

  it 'refreshes token' do
    user = create(:user)
    token, = Warden::JWTAuth::UserEncoder.new.call(user, :user, nil)
    post '/users/refresh', headers: { 'Authorization' => "Bearer #{token}" }
    expect(response).to have_http_status(:ok)
    json = JSON.parse(response.body)
    expect(json['token']).to be_present
  end
end
