RSpec.describe(Transponder::GraphQL::Queries::FetchInvoice) do
  let(:carrier_class) do
    response = self.response

    Class.new do
      define_singleton_method(:scac) { 'TEST' }
      define_method(:initialize) { |*, **| nil }
      define_method(:invoice) { |*| response }
    end
  end
  let(:invoice) { result.dig('data', 'fetchInvoice') }
  let(:query) do
    <<~GRAPHQL
      query($carrier: CarrierInput!) {
        fetchInvoice(carrier: $carrier, trackingNumber: "123") {
          document { contentType dataBase64 parts { contentType dataBase64 } }
          number
        }
      }
    GRAPHQL
  end
  let(:response) { FreightKit::InvoiceResponse.new(lines: [], number: 'INV-1', parts:) }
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

  context 'when the invoice has no parts' do
    let(:parts) { [] }

    it { expect(result['errors']).to(be_nil) }
    it { expect(invoice).to(eq('document' => nil, 'number' => 'INV-1')) }
  end

  context 'when the invoice has a part' do
    let(:parts) { [FreightKit::DocumentResponse::Part.new(content_type: 'application/pdf', data: "%PDF-1.4\n")] }

    it do
      expect(invoice['document']).to(
        eq(
          'contentType' => 'application/pdf',
          'dataBase64' => Base64.strict_encode64("%PDF-1.4\n"),
          'parts' => [{ 'contentType' => 'application/pdf', 'dataBase64' => Base64.strict_encode64("%PDF-1.4\n") }]
        )
      )
    end
  end
end
