module Transponder
  module GraphQL
    module Types
      class DocumentResponseType < BaseObject
        field :document, Types::DocumentType, null: true
        field :error, String, null: true
        field :request, String

        def document = object.parts.presence
        def request = HostCredentials.redact(object.request&.to_s)
      end
    end
  end
end
