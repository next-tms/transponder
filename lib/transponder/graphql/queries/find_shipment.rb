require 'freight_kit'

module Transponder
  module GraphQL
    module Queries
      # Finds the carrier's shipment, and so its PRO, by our references. `FetchPro` finds it by pickup number instead.
      class FindShipment < ::GraphQL::Schema::Resolver
        include CarrierErrors

        description 'Finds the one shipment at the carrier that matches our references, locations, dates and weight'

        EXCEPTIONS = {
          ::FreightKit::AmbiguousShipmentError => { code: 'AMBIGUOUS_SHIPMENT' },
          ::FreightKit::ExpiredCredentialsError => { code: 'INVALID_CREDENTIALS_ERROR' },
          ::FreightKit::HTTPError => { code: 'API_ERROR' },
          ::FreightKit::InvalidCredentialsError => { code: 'INVALID_CREDENTIALS_ERROR' },
          ::FreightKit::ResponseError => { code: 'API_ERROR' },
          ::FreightKit::ShipmentNotFoundError => { code: 'NOT_FOUND' },
          ::HTTPX::Error => { code: 'API_ERROR' },
          ::NotImplementedError => { code: 'NOT_IMPLEMENTED_ERROR' },
          ::SystemCallError => { code: 'API_ERROR' },
          Types::CarrierInputType::CarrierNotFoundError => { code: 'CARRIER_NOT_KNOWN_ERROR' }
        }.freeze

        type Types::ShipmentSearchResponseType, null: true

        argument :carrier, Types::CarrierInputType, required: true
        argument :delivered_on, ::GraphQL::Types::ISO8601Date, required: false
        argument :destination, Types::LocationInputType, required: true, description: 'Compared by country and postal code'
        argument :origin, Types::LocationInputType, required: true, description: 'Compared by country and postal code'
        argument :pickup_on, ::GraphQL::Types::ISO8601Date, required: false
        argument :references, Types::ShipmentReferencesInputType, required: true
        argument :weight, Types::WeightInputType, required: false, description: 'Only ranks matches, since carriers reweigh'

        # `FreightKit::Carrier#find_shipment` returns its errors in the response. An ambiguous search keeps its
        # `candidates` beside the error, and any other error leaves no data.
        def resolve(carrier:, **)
          response = carrier.find_shipment(**)
          return response unless response.error

          raise_error(response.error)
          response if response.error.is_a?(::FreightKit::AmbiguousShipmentError)
        rescue *EXCEPTIONS.keys => e
          raise_error(e)
        end
      end
    end
  end
end
