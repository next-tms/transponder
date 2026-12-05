module Transponder
  module GraphQL
    module Types
      # @note `object` is a `FreightKit::SearchResponse`.
      class ShipmentSearchResponseType < BaseObject
        field :candidates, [ShipmentSearchResultType], null: false, description: 'Shipments that match, best first'
        field :request, ::GraphQL::Types::JSON, null: true
        field :response, ::GraphQL::Types::JSON, null: true
        field :result, ShipmentSearchResultType, null: true, description: 'The one best match, `null` when ambiguous'

        def request = HostCredentials.redact(object.request)
        def response = HostCredentials.redact(object.response)
      end
    end
  end
end
