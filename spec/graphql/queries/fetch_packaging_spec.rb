RSpec.describe(Transponder::GraphQL::Queries::FetchPackaging) do
  let(:query) do
    <<~GRAPHQL
      query($code: PackagingCategory!) {
        fetchPackaging(code: $code) { code pallet }
      }
    GRAPHQL
  end
  let(:result) { Transponder::GraphQL::TransponderSchema.execute(query, variables: { code: }) }
  let(:packaging) { result.dig('data', 'fetchPackaging') }

  context 'when code is container_20ft' do
    let(:code) { 'container_20ft' }

    it { expect(packaging).to(eq('code' => 'container_20ft', 'pallet' => false)) }
  end

  context 'when code is pallet' do
    let(:code) { 'pallet' }

    it { expect(packaging).to(eq('code' => 'pallet', 'pallet' => true)) }
  end

  context 'when code is unknown' do
    let(:code) { 'carton' }

    it { expect(result['errors']).to(be_present) }
  end
end
