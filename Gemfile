source 'https://rubygems.org'

ruby '3.2.2'

gem 'rails', '~> 7.1'
gem 'pg', '~> 1.1'
gem 'puma', '~> 6.0'
gem 'bootsnap', require: false

# Auth & Inter-service
gem 'jwt', '~> 2.7'
gem 'faraday', '~> 2.7'

# Background jobs
gem 'redis', '~> 5.0'
gem 'sidekiq', '~> 7.0'

# API
gem 'rack-cors'
gem 'active_model_serializers', '~> 0.10'
gem 'pagy', '~> 6.0'

group :development, :test do
  gem 'byebug'
  gem 'rspec-rails', '~> 6.0'
  gem 'factory_bot_rails'
  gem 'faker'
  gem 'shoulda-matchers', '~> 5.0'
  gem 'database_cleaner-active_record'
end
