module Transponder
  module GraphQL
    module Queries
      class FetchEvents < ::GraphQL::Schema::Resolver
        type [::Transponder::GraphQL::Types::Event], null: false

        def resolve
          ::Transponder::GraphQL::Types::EventCategory::EVENTS.map { |type_code| FreightKit::ShipmentEvent.new(type_code:) }
        end
      end
    end
  end
end
