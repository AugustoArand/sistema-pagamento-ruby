Devise.setup do |config|
  config.mailer_sender = ENV.fetch('DEVISE_MAILER_SENDER', 'no-reply@example.com')
  require 'devise/orm/active_record'

  # Configure JWT
  jwt_secret = ENV['DEVISE_JWT_SECRET_KEY'] || Rails.application.credentials.devise_jwt_secret
  if jwt_secret.present?
    config.jwt do |jwt|
      jwt.secret = jwt_secret
      # Dispatch token on sign in and on registration (POST /users)
      jwt.dispatch_requests = [['POST', %r{^/users/sign_in$}], ['POST', %r{^/users$}]]
      jwt.revocation_requests = [['DELETE', %r{^/users/sign_out$}]]
      jwt.expiration_time = 14.days.to_i
    end
  end

  # For API-only apps, disable navigational formats so Devise doesn't redirect
  config.navigational_formats = []

  # Other config options can be set as needed
end
