module Transponder
  module GraphQL
    module Types
      class FileType < BaseObject
        field :content_type, String, null: false
        field :data_base64, String, description: 'Bineary content encoded as Base64', null: false

        class << self
          def from(file) = { content_type: content_type(file), data_base64: data_base64(file) }

          private

          def content_type(file)
            return unless file.content_type.presence || file.data

            file.content_type.presence || MimeMagic.by_magic(file.data)
          end

          # Handle non UTF-8 string responses from Document Response
          def data_base64(file) = (Base64.strict_encode64(file.data) if file.data)
        end
      end
    end
  end
end
