# auto_register: false
require 'hanami/action'

module Transponder
  class Action < Hanami::Action
    ROUTER_PARAMS = 'router.params'.freeze

    def call(env)
      super
    ensure
      filter_router_params(env)
    end

    private

    def _handle_exception(request, response, exception)
      filter_router_params(request.env)

      super
    end

    def filter_router_params(env)
      return unless env.is_a?(Hash) && env.key?(ROUTER_PARAMS)

      env[ROUTER_PARAMS] = LogFilter.call(env[ROUTER_PARAMS])
    end
  end
end
