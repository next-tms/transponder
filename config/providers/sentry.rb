Hanami.app.register_provider(:sentry) do
  start do
    Sentry.init do |config|
      config.dsn = ENV.fetch('SENTRY_DSN', nil)
      config.enabled_environments = ['production']
      config.environment = Hanami.env.to_s

      # Exception messages can quote carrier requests, so redact Next TMS credentials and credential-like arguments
      config.before_send = ->(event, _hint) do
        exceptions = event.exception&.values || []
        exceptions.each do |exception|
          exception.value = Transponder::LogFilter.call(Transponder::GraphQL::HostCredentials.redact(exception.value))
        end

        event
      end
    end
  end
end
