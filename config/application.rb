require_relative 'boot'

require 'rails/all'

Bundler.require(*Rails.groups)

module BookingService
  class Application < Rails::Application
    config.load_defaults 7.1
    config.api_only = true
    config.time_zone = 'UTC'
    config.active_record.default_timezone = :utc
    config.eager_load_paths << Rails.root.join('app/services')

    # Sidekiq for background notification dispatch
    config.active_job.queue_adapter = :sidekiq

    if ENV['RAILS_LOG_TO_STDOUT'].present?
      logger = ActiveSupport::Logger.new($stdout)
      logger.formatter = config.log_formatter
      config.logger = ActiveSupport::TaggedLogging.new(logger)
    end
  end
end
