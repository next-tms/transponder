module Transponder
  module GraphQL
    module Queries
      class FetchDocument < ::GraphQL::Schema::Resolver
        include CarrierDeadline
        include CarrierErrors

        EXCEPTIONS = {
          DeadlineExceededError => { code: 'TIMEOUT_ERROR' },
          ::FreightKit::DocumentNotFoundError => { code: 'NOT_FOUND' },
          ::FreightKit::ExpiredCredentialsError => { code: 'INVALID_CREDENTIALS_ERROR' },
          ::FreightKit::HTTPError => { code: 'API_ERROR' },
          ::FreightKit::InvalidCredentialsError => { code: 'INVALID_CREDENTIALS_ERROR' },
          ::FreightKit::ResponseError => { code: 'API_ERROR' },
          ::HTTPX::Error => { code: 'API_ERROR' },
          ::NotImplementedError => { code: 'NOT_IMPLEMENTED_ERROR' }
        }.freeze

        type ::Transponder::GraphQL::Types::DocumentResponseType, null: true

        argument :carrier, Types::CarrierInputType, required: true
        argument :document_type, ::Transponder::GraphQL::Types::DocumentCategory, required: true
        argument :tracking_number, String, required: true

        def resolve(carrier:, document_type:, tracking_number:)
          with_deadline("Carrier did not return the document within #{DEADLINE_IN_WORDS}") do
            case document_type
            in :pod then carrier.pod(tracking_number)
            in :scanned_bol then carrier.scanned_bol(tracking_number)
            end
          end
        rescue *EXCEPTIONS.keys => e
          raise_error(e)
        end
      end
    end
  end
end
