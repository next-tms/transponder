RSpec.describe(Transponder::GraphQL::Queries::FetchDocument) do
  let(:carrier_class) do
    response = self.response

    Class.new do
      define_singleton_method(:scac) { 'TEST' }
      define_method(:initialize) { |*, **| nil }
      define_method(:pod) { |_tracking_number| response.call }
    end
  end
  let(:document) { result.dig('data', 'fetchDocument', 'document') }
  let(:error) { result['errors']&.first }
  let(:query) do
    <<~GRAPHQL
      query($carrier: CarrierInput!) {
        fetchDocument(carrier: $carrier, documentType: POD, trackingNumber: "123") {
          document { contentType dataBase64 parts { contentType dataBase64 } }
        }
      }
    GRAPHQL
  end
  let(:response) do
    parts = self.parts

    -> { FreightKit::DocumentResponse.new(parts:) }
  end
  let(:result) { Transponder::GraphQL::TransponderSchema.execute(query, variables:) }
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
        scac: 'TEST'
      }
    }
  end

  before { allow(FreightKit::Carriers).to(receive(:all).and_return([carrier_class])) }

  context 'when the carrier does not answer before the deadline' do
    let(:response) { -> { sleep(5) } }

    before { stub_const('Transponder::GraphQL::CarrierDeadline::DEADLINE', 0.1.seconds) }

    it do
      expect(error).to(include('extensions' => { 'code' => 'TIMEOUT_ERROR' },
                               'message' => 'Carrier did not return the document within two minutes'))
    end

    it { expect(result.dig('data', 'fetchDocument')).to(be_nil) }
  end

  context 'when the document has no parts' do
    let(:parts) { [] }

    it { expect(result['errors']).to(be_nil) }
    it { expect(document).to(be_nil) }
  end

  context 'when the document has several parts' do
    let(:parts) do
      [
        FreightKit::DocumentResponse::Part.new(content_type: 'image/png', data: "\x89PNG page 1".b),
        FreightKit::DocumentResponse::Part.new(content_type: 'image/png', data: "\x89PNG page 2".b)
      ]
    end

    it { expect(document['contentType']).to(eq('image/png')) }
    it { expect(document['dataBase64']).to(eq(Base64.strict_encode64("\x89PNG page 1".b))) }

    it do
      expect(document['parts']).to(
        eq(
          [
            { 'contentType' => 'image/png', 'dataBase64' => Base64.strict_encode64("\x89PNG page 1".b) },
            { 'contentType' => 'image/png', 'dataBase64' => Base64.strict_encode64("\x89PNG page 2".b) }
          ]
        )
      )
    end
  end

  context 'when a part has no content type' do
    let(:parts) { [FreightKit::DocumentResponse::Part.new(content_type: nil, data: "%PDF-1.4\n")] }

    it { expect(document['parts'].sole['contentType']).to(eq('application/pdf')) }
  end
end
