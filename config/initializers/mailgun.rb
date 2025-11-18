# Configure Mailgun as an optional ActionMailer delivery method.
if ENV['MAILGUN_API_KEY'].present? && ENV['MAILGUN_DOMAIN'].present?
  # mailgun_rails expects settings in config.action_mailer.mailgun_settings
  Rails.application.config.action_mailer.mailgun_settings = {
    api_key: ENV['MAILGUN_API_KEY'],
    domain: ENV['MAILGUN_DOMAIN']
  }

  if ENV['MAILER_DELIVERY_METHOD'] == 'mailgun'
    Rails.application.config.action_mailer.delivery_method = :mailgun
  end
end
