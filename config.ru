require __dir__ + '/lib/navplanner'

if ENV['SENTRY_DSN']
  Sentry.init do |config|
    config.dsn = ENV.fetch('SENTRY_DSN')
  end
  use Sentry::Rack::CaptureExceptions
end

run NavplannerWeb
