module Transponder
  module GraphQL
    module Types
      class QueryType < BaseObject
        # Add `node(id: ID!) and `nodes(ids: [ID!]!)`
        include ::GraphQL::Types::Relay::HasNodeField
        include ::GraphQL::Types::Relay::HasNodesField

        field :fetch_carrier, resolver: ::Transponder::GraphQL::Queries::FetchCarrier
        field :fetch_carriers, resolver: ::Transponder::GraphQL::Queries::FetchCarriers
        field :fetch_countries, resolver: ::Transponder::GraphQL::Queries::FetchCountries
        field :fetch_document, resolver: ::Transponder::GraphQL::Queries::FetchDocument
        field :fetch_event, resolver: ::Transponder::GraphQL::Queries::FetchEvent
        field :fetch_events, resolver: ::Transponder::GraphQL::Queries::FetchEvents
        field :fetch_invoice, resolver: ::Transponder::GraphQL::Queries::FetchInvoice
        field :fetch_packaging, resolver: ::Transponder::GraphQL::Queries::FetchPackaging
        field :fetch_packagings, resolver: ::Transponder::GraphQL::Queries::FetchPackagings
        field :fetch_pro,
              resolver: ::Transponder::GraphQL::Queries::FetchPro,
              deprecation_reason: 'Use `findShipment` with `references: { pickupNumber: [...] }`.'
        field :fetch_rates, resolver: ::Transponder::GraphQL::Queries::FetchRates
        field :fetch_tracking, resolver: ::Transponder::GraphQL::Queries::FetchTracking
        field :find_shipment, resolver: ::Transponder::GraphQL::Queries::FindShipment
      end
    end
  end
end
