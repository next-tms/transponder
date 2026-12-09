require 'active_support/core_ext/integer/time'
require 'timeout'

module Transponder
  module GraphQL
    # Ends a carrier call that runs past `DEADLINE` with `DeadlineExceededError`, so the caller gets `TIMEOUT_ERROR`
    # instead of its own HTTP timeout. Include it in a resolver that includes `CarrierErrors`.
    module CarrierDeadline
      class DeadlineExceededError < StandardError; end

      # Above FreightKit's 65 s `total_request_timeout`, so FreightKit reports a slow carrier first. Below the TMS's
      # 150 s `total_request_timeout`, so the TMS gets this error instead of its own timeout.
      DEADLINE = 2.minutes
      DEADLINE_IN_WORDS = 'two minutes'.freeze

      private

      # @param [String] message
      def with_deadline(message, &) = Timeout.timeout(DEADLINE, DeadlineExceededError, message, &)
    end
  end
end
