Rails.application.configure do
  config.cache_classes = true
  config.eager_load = true
  config.consider_all_requests_local = false
  config.log_level = :info
  config.log_tags = [:request_id]
  config.force_ssl = true
  config.active_support.report_deprecations = false
  config.active_record.dump_schema_after_migration = false
end
