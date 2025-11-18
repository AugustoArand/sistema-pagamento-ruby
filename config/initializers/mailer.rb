Rails.application.config.action_mailer.default_url_options = {
  host: ENV.fetch('APP_HOST', 'localhost'),
  port: ENV.fetch('APP_PORT', 3000)
}

Rails.application.config.action_mailer.delivery_method = (ENV['MAILER_DELIVERY_METHOD'] || 'smtp').to_sym

if Rails.env.development?
  Rails.application.config.action_mailer.delivery_method = :letter_opener
end
