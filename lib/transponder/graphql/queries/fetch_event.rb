module Transponder
  module GraphQL
    module Queries
      class FetchEvent < ::GraphQL::Schema::Resolver
        type ::Transponder::GraphQL::Types::Event, null: false

        argument :code, ::Transponder::GraphQL::Types::EventCategory, required: true

        def resolve(code:) = FreightKit::ShipmentEvent.new(type_code: code)
      end
    end
  end
end
