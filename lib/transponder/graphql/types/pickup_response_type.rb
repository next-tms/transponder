module Transponder
  module GraphQL
    module Types
      class PickupResponseType < BaseObject
        field :error, String, null: true
        field :labels, [Types::FileType], null: false
        field :pickup_number, String, null: true
        field :request, ::GraphQL::Types::JSON, null: false
        field :response, ::GraphQL::Types::JSON, null: false

        def labels = object.labels.to_a.map { |label| FileType.from(label) }
        def request = HostCredentials.redact(object.request)
        def response = HostCredentials.redact(object.response)
      end
    end
  end
end
