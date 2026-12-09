module Transponder
  module GraphQL
    module Queries
      class FetchRates < ::GraphQL::Schema::Resolver
        include CarrierDeadline
        include CarrierErrors

        EXCEPTIONS = {
          DeadlineExceededError => { code: 'TIMEOUT_ERROR' },
          ::FreightKit::ExpiredCredentialsError => { code: 'INVALID_CREDENTIALS_ERROR' },
          ::FreightKit::HTTPError => { code: 'API_ERROR' },
          ::FreightKit::InvalidCredentialsError => { code: 'INVALID_CREDENTIALS_ERROR' },
          ::FreightKit::ResponseError => { code: 'API_ERROR' },
          ::FreightKit::UnserviceableAccessorialsError => { code: 'NOT_SERVICEABLE_ERROR' },
          ::FreightKit::UnserviceableError => { code: 'NOT_SERVICEABLE_ERROR' },
          ::HTTPX::Error => { code: 'API_ERROR' },
          ::NotImplementedError => { code: 'NOT_IMPLEMENTED_ERROR' }
        }.freeze

        type ::Transponder::GraphQL::Types::RateResponseType, null: true

        argument :carrier, Types::CarrierInputType, required: true
        argument :shipment, Types::ShipmentInputType, required: true

        def resolve(carrier:, shipment:)
          result = with_deadline("Carrier did not return rates within #{DEADLINE_IN_WORDS}") { carrier.find_rates(shipment:) }
          return result if result.error.blank?

          raise result.error
        rescue *EXCEPTIONS.keys => e
          raise_error(e)
        end
      end
    end
  end
end
