RSpec.describe(Transponder::GraphQL::Types::CarrierInputType) do
  let(:carrier_class) do
    raised = self.raised

    Class.new do
      define_singleton_method(:scac) { 'TEST' }
      define_method(:initialize) { |*, **| raised && raise(raised) }
      define_method(:find_tracking_info) { |_tracking_number| Struct.new(:tracking_number).new('123') }
    end
  end
  let(:error) { result['errors']&.first }
  let(:query) do
    <<~GRAPHQL
      query($carrier: CarrierInput!) {
        fetchTracking(carrier: $carrier, trackingNumber: "123") { trackingNumber }
      }
    GRAPHQL
  end
  let(:raised) { nil }
  let(:result) { Transponder::GraphQL::TransponderSchema.execute(query, variables:) }
  let(:scac) { 'TEST' }
  let(:variables) do
    {
      carrier: {
        carrierCredentials: [{ password: 'password', type: 'website', username: 'username' }],
        customerLocation: {
          address1: '123 Main St',
          city: 'Springfield',
          contact: { name: 'Example Shipper' },
          country: { alpha3: 'USA' },
          postalCode: '90266',
          regionAbbreviation: 'CA'
        },
        scac:
      }
    }
  end

  before { allow(FreightKit::Carriers).to(receive(:all).and_return([carrier_class])) }

  context 'when the carrier is known' do
    it { expect(result.to_h).to(eq('data' => { 'fetchTracking' => { 'trackingNumber' => '123' } })) }
  end

  context 'when the carrier is not known' do
    let(:message) { 'Carrier with SCAC code ZZZZ not found' }
    let(:scac) { 'zzzz' }

    it { expect(error).to(include('extensions' => { 'code' => 'CARRIER_NOT_KNOWN_ERROR' }, 'message' => message)) }
    it { expect(result.dig('data', 'fetchTracking')).to(be_nil) }
  end

  context 'when the carrier rejects the credentials' do
    let(:raised) { FreightKit::InvalidCredentialsError.new('Test#new: `Credential` of type(s) missing: api') }

    it { expect(error).to(include('extensions' => { 'code' => 'INVALID_CREDENTIALS_ERROR' }, 'message' => raised.message)) }
    it { expect(result.dig('data', 'fetchTracking')).to(be_nil) }
  end

  context 'when the credential error message contains a host credential' do
    let(:raised) { FreightKit::InvalidCredentialsError.new('Rejected key host-secret') }

    around do |example|
      ENV['FREIGHT_KIT_CARRIER_TEST_PROVIDER_API_KEY'] = 'host-secret'
      example.run
    ensure
      ENV.delete('FREIGHT_KIT_CARRIER_TEST_PROVIDER_API_KEY')
    end

    it { expect(error['message']).to(eq('Rejected key [FILTERED]')) }
  end

  context 'when the carrier raises ArgumentError' do
    let(:raised) { ArgumentError.new('Bug') }

    it { expect { result }.to(raise_error(ArgumentError, 'Bug')) }
  end
end
