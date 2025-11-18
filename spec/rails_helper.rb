ENV['RAILS_ENV'] ||= 'test'
require File.expand_path('../config/environment', __dir__) rescue nil
require 'rspec/rails' rescue nil

Dir[Rails.root.join('spec', 'support', '**', '*.rb')].each { |f| require f } if defined?(Rails)

RSpec.configure do |config|
  config.include FactoryBot::Syntax::Methods if defined?(FactoryBot)
  config.use_transactional_fixtures = true if defined?(ActiveRecord::Base)
end
