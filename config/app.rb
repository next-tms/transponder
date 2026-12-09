require 'freight_kit'
require 'hanami'
require 'sentry-ruby'

module Transponder
  class App < Hanami::App
    config.inflections do |inflections|
      inflections.acronym('GraphiQL')
      inflections.acronym('GraphQL')
      inflections.acronym('ISO')
      inflections.acronym('SCAC')
    end

    config.middleware.use(:body_parser, :json)
    config.middleware.use(Sentry::Rack::CaptureExceptions)
  end
end
