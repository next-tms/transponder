module Transponder
  module GraphQL
    module Types
      class CarrierInputType < ::GraphQL::Schema::InputObject
        class CarrierNotFoundError < StandardError; end

        # `prepare` runs before the resolver, so its errors become GraphQL errors here, not in the resolver's `rescue`.
        EXCEPTIONS = {
          ::FreightKit::InvalidCredentialsError => { code: 'INVALID_CREDENTIALS_ERROR' },
          CarrierNotFoundError => { code: 'CARRIER_NOT_KNOWN_ERROR' }
        }.freeze

        argument :carrier_credentials, [CarrierCredentialInputType], required: true
        argument :customer_location, CustomerLocationInputType, required: true
        argument :scac, String, required: true
        argument :tariff, TariffInputType, required: false

        def prepare
          carrier = ::FreightKit::Carriers.all.find { |carrier| carrier.scac&.downcase == scac.to_s.downcase }
          raise CarrierNotFoundError, "Carrier with SCAC code #{scac.upcase} not found" unless carrier

          credentials = carrier_credentials.map { |credential| credential.to_credential(scac: carrier.scac) }
          kwargs = { customer_location:, tariff: }.compact

          carrier.new(credentials, **kwargs)
        rescue *EXCEPTIONS.keys => e
          code = EXCEPTIONS.find { |klass, _options| e.is_a?(klass) }.last[:code]

          raise ::GraphQL::ExecutionError.new(HostCredentials.redact(e.message), extensions: { code: })
        end
      end
    end
  end
end
