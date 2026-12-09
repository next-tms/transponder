RSpec.describe(Transponder::GraphQL::Mutations::CreatePickup) do
  let(:carrier_class) do
    pickup = self.pickup

    Class.new do
      define_singleton_method(:scac) { 'TEST' }
      define_method(:initialize) { |*, **| nil }
      define_method(:create_pickup) { |**| pickup.call }
    end
  end
  let(:error) { result['errors']&.first }
  let(:location) { { country: { alpha3: 'USA' }, postalCode: '90266', regionAbbreviation: 'CA' } }
  let(:package) do
    {
      dimensions: { height: length, length:, width: length },
      hazardous: false,
      packaging: 'pallet',
      weight: { amount: 500.0, unit: 'lb' }
    }
  end
  let(:length) { { amount: 48.0, unit: 'in' } }
  let(:query) do
    <<~GRAPHQL
      mutation($carrier: CarrierInput!, $shipment: ShipmentInput!) {
        createPickup(
          carrier: $carrier
          dispatcher: { name: "Example Dispatcher" }
          pickupFrom: "2026-11-20T09:00:00-08:00"
          pickupTo: "2026-11-20T17:00:00-08:00"
          scac: "TEST"
          shipment: $shipment
        ) { pickupNumber }
      }
    GRAPHQL
  end
  let(:result) { Transponder::GraphQL::TransponderSchema.execute(query, variables:) }
  let(:variables) do
    {
      carrier: {
        carrierCredentials: [{ password: 'password', type: 'website', username: 'username' }],
        customerLocation: location.merge(address1: '123 Main St', city: 'Springfield', contact: { name: 'Example' }),
        scac: 'TEST'
      },
      shipment: {
        declaredValue: { currency: 'USD', fractional: 0 },
        destination: location,
        origin: location,
        packages: [package],
        pickupAt: { iso8601: '2026-11-20T09:00:00-08:00' }
      }
    }
  end

  before do
    allow(FreightKit::Carriers).to(receive(:all).and_return([carrier_class]))
    stub_const('Transponder::GraphQL::CarrierDeadline::DEADLINE', 0.1.seconds)
  end

  # The carrier may book the pickup after the deadline, so the message must not say that the pickup failed.
  context 'when the carrier does not confirm the pickup before the deadline' do
    let(:pickup) { -> { sleep(5) } }

    it { expect(error).to(include('extensions' => { 'code' => 'TIMEOUT_ERROR' })) }
    it { expect(result['data']).to(be_nil) }

    it do
      expect(error['message']).to(
        eq('Carrier did not confirm the pickup within 0.1 seconds. Check with the carrier before dispatching again.')
      )
    end
  end

  context 'when the carrier confirms the pickup before the deadline' do
    let(:pickup) { -> { Struct.new(:error, :pickup_number).new(nil, 'P123') } }

    it { expect(result.to_h).to(eq('data' => { 'createPickup' => { 'pickupNumber' => 'P123' } })) }
  end
end
