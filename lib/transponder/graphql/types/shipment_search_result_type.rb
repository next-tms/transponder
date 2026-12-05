module Transponder
  module GraphQL
    module Types
      # @note `object` is a `FreightKit::SearchResult`.
      class ShipmentSearchResultType < BaseObject
        field :delivered_on, ::GraphQL::Types::ISO8601Date, null: true
        field :destination, LocationType, null: true
        field :matched_references, [String], null: false, description: 'The searched references that found the shipment'
        field :origin, LocationType, null: true
        field :picked_up_on, ::GraphQL::Types::ISO8601Date, null: true
        field :references, ShipmentReferencesType, null: false, description: "The shipment's references at the carrier"
        field :tracking_number, String, null: false
        field :weight, WeightType, null: true

        def matched_references = object.matched_references.to_a
        def references = object.references.to_h
      end
    end
  end
end
