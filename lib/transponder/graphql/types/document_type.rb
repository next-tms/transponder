module Transponder
  module GraphQL
    module Types
      class DocumentType < BaseObject
        field :content_type, String, deprecation_reason: 'Use `parts`', null: false
        field :data_base64, String, deprecation_reason: 'Use `parts`', null: false
        field :parts, [FileType], description: 'Files of the document in order, such as one image per page', null: false

        def content_type = parts.first[:content_type]
        def data_base64 = parts.first[:data_base64]
        def parts = @parts ||= object.map { |part| FileType.from(part) }
      end
    end
  end
end
