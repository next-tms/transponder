RSpec.describe(Transponder::GraphQL::Queries::FindShipment) do
  let(:arguments) { [] }
  let(:candidate) do
    FreightKit::SearchResult.new(
      delivered_on: Date.new(2026, 11, 20),
      destination: FreightKit::Location.new(country: ActiveUtils::Country.find('US'), postal_code: '81625'),
      matched_references: ['68408'],
      picked_up_on: Date.new(2026, 11, 17),
      references: { bol_number: ['68408'], other: ['X1'] },
      tracking_number: '5056493',
      weight: Measured::Weight.new(500, :lb)
    )
  end
  let(:carrier_class) do
    arguments = self.arguments
    search = self.search

    Class.new do
      define_singleton_method(:scac) { 'TEST' }
      define_method(:initialize) { |*, **| nil }
      define_method(:find_shipment) do |**kwargs|
        arguments << kwargs
        search.call
      end
    end
  end
  let(:customer_location) do
    {
      address1: '123 Main St',
      city: 'Springfield',
      contact: { name: 'Example Shipper' },
      country: { alpha3: 'USA' },
      postalCode: '90266',
      regionAbbreviation: 'CA'
    }
  end
  let(:data) { result.dig('data', 'findShipment') }
  let(:error) { result['errors']&.first }
  let(:query) do
    <<~GRAPHQL
      query($carrier: CarrierInput!) {
        findShipment(
          carrier: $carrier
          destination: { country: { alpha3: USA }, postalCode: "81625" }
          origin: { country: { alpha3: USA }, postalCode: "90039" }
          pickupOn: "2026-11-17"
          references: { bolNumber: ["68408"], unlabeled: ["26837"] }
          weight: { amount: 500, unit: lb }
        ) {
          candidates { trackingNumber }
          result {
            deliveredOn
            destination { postalCode }
            matchedReferences
            pickedUpOn
            references { bolNumber other poNumber }
            trackingNumber
            weight { lb }
          }
        }
      }
    GRAPHQL
  end
  let(:result) { Transponder::GraphQL::TransponderSchema.execute(query, variables:) }
  let(:search) do
    raised = self.raised # `let` is not thread-safe across GraphQL::Dataloader fibers

    -> { raise(raised) }
  end
  let(:variables) do
    {
      carrier: {
        carrierCredentials: [{ password: 'password', type: 'website', username: 'username' }],
        customerLocation: customer_location,
        scac: 'TEST'
      }
    }
  end

  before { allow(FreightKit::Carriers).to(receive(:all).and_return([carrier_class])) }

  {
    HTTPX::ConnectionError.new('Connection refused') => 'API_ERROR',
    NotImplementedError.new('#find_shipment is not supported by Test.') => 'NOT_IMPLEMENTED_ERROR'
  }.each do |raised_error, code|
    context "when the carrier raises #{raised_error.class}" do
      let(:raised) { raised_error }

      it { expect(error).to(include('extensions' => { 'code' => code }, 'message' => raised_error.message)) }
      it { expect(data).to(be_nil) }
    end
  end

  {
    FreightKit::HTTPError.new(body: 'Bad Gateway', code: 502) => 'API_ERROR',
    FreightKit::InvalidCredentialsError.new('Invalid credentials') => 'INVALID_CREDENTIALS_ERROR',
    FreightKit::RateLimitError.new(body: 'Slow down', code: 429) => 'API_ERROR',
    FreightKit::ShipmentNotFoundError.new('Not found') => 'NOT_FOUND',
    HTTPX::TimeoutError.new(30, 'Timed out after 30 seconds') => 'API_ERROR',
    Errno::ECONNRESET.new => 'API_ERROR'
  }.each do |response_error, code|
    context "when the response has #{response_error.class}" do
      let(:search) { -> { FreightKit::SearchResponse.new(candidates: [], error: response_error) } }

      it { expect(error).to(include('extensions' => { 'code' => code }, 'message' => response_error.message)) }
      it { expect(data).to(be_nil) }
    end
  end

  context 'when the response is ambiguous' do
    let(:search) do
      candidate = self.candidate

      -> { FreightKit::SearchResponse.new(candidates: [candidate, candidate], error: FreightKit::AmbiguousShipmentError.new('2 shipments match')) }
    end

    it { expect(error).to(include('extensions' => { 'code' => 'AMBIGUOUS_SHIPMENT' }, 'message' => '2 shipments match')) }
    it { expect(data).to(eq('candidates' => [{ 'trackingNumber' => '5056493' }] * 2, 'result' => nil)) }
  end

  context 'when the response has an error without a message' do
    let(:search) { -> { FreightKit::SearchResponse.new(candidates: [], error: FreightKit::ShipmentNotFoundError.new) } }

    it { expect(error).to(include('extensions' => { 'code' => 'NOT_FOUND' }, 'message' => 'Shipment not found')) }
  end

  context 'when the carrier raises an unknown error' do
    let(:raised) { RuntimeError.new('Bug') }

    it { expect { result }.to(raise_error(RuntimeError, 'Bug')) }
  end

  context 'when the carrier does not answer before the deadline' do
    let(:search) { -> { sleep(5) } }

    before { stub_const('Transponder::GraphQL::CarrierDeadline::DEADLINE', 0.1.seconds) }

    it do
      expect(error).to(include('extensions' => { 'code' => 'TIMEOUT_ERROR' },
                               'message' => 'Carrier did not return a shipment search within two minutes'))
    end

    it { expect(result.dig('data', 'findShipment')).to(be_nil) }
  end

  context 'when the carrier finds the shipment' do
    let(:search) do
      candidate = self.candidate

      -> { FreightKit::SearchResponse.new(candidates: [candidate], result: candidate) }
    end

    it { expect(error).to(be_nil) }
    it { expect(data['candidates']).to(eq([{ 'trackingNumber' => '5056493' }])) }

    it do
      expect(data['result']).to(
        eq(
          'deliveredOn' => '2026-11-20',
          'destination' => { 'postalCode' => '81625' },
          'matchedReferences' => ['68408'],
          'pickedUpOn' => '2026-11-17',
          'references' => { 'bolNumber' => ['68408'], 'other' => ['X1'], 'poNumber' => [] },
          'trackingNumber' => '5056493',
          'weight' => { 'lb' => 500.0 }
        )
      )
    end

    it 'passes the search to the carrier' do
      result

      expect(arguments.sole).to(
        include(
          pickup_on: Date.new(2026, 11, 17),
          references: { bol_number: ['68408'], nil => ['26837'] },
          weight: Measured::Weight.new(500, :lb)
        )
      )
    end

    it 'passes the locations to the carrier' do
      result

      expect(arguments.sole.values_at(:destination, :origin).map(&:postal_code)).to(eq(['81625', '90039']))
    end
  end
end
