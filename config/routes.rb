require 'sidekiq/web'

# Protect Sidekiq Web UI with basic auth using env vars SIDEKIQ_WEB_USERNAME and SIDEKIQ_WEB_PASSWORD.
if ENV['SIDEKIQ_WEB_USERNAME'].present? && ENV['SIDEKIQ_WEB_PASSWORD'].present?
  Sidekiq::Web.use Rack::Auth::Basic do |username, password|
    secure_user = ENV['SIDEKIQ_WEB_USERNAME']
    secure_pass = ENV['SIDEKIQ_WEB_PASSWORD']
    begin
      ActiveSupport::SecurityUtils.secure_compare(::Digest::SHA256.hexdigest(username), ::Digest::SHA256.hexdigest(secure_user)) &&
        ActiveSupport::SecurityUtils.secure_compare(::Digest::SHA256.hexdigest(password), ::Digest::SHA256.hexdigest(secure_pass))
    rescue StandardError
      false
    end
  end
end

Rails.application.routes.draw do
  # health check
  get 'up' => 'rails/health#show', as: :rails_health_check

  devise_for :users, controllers: { sessions: 'users/sessions', registrations: 'users/registrations' }
  post 'users/refresh', to: 'users/tokens#refresh'

  namespace :api do
    namespace :v1 do
      resources :appointments, only: [:create, :show, :index]
      post 'webhooks/stripe', to: 'webhooks#stripe'
    end
  end

  mount Sidekiq::Web => '/sidekiq'
end

