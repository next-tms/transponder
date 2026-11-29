RSpec.describe(Transponder::GraphQL::Queries::FetchEvent) do
  let(:query) do
    <<~GRAPHQL
      query($code: EventCategory!) {
        fetchEvent(code: $code) { code }
      }
    GRAPHQL
  end
  let(:result) { Transponder::GraphQL::TransponderSchema.execute(query, variables: { code: }) }
  let(:event) { result.dig('data', 'fetchEvent') }

  context 'when code is DELIVERED' do
    let(:code) { 'DELIVERED' }

    it { expect(event).to(eq('code' => 'DELIVERED')) }
  end

  context 'when code is unknown' do
    let(:code) { 'TELEPORTED' }

    it { expect(result['errors']).to(be_present) }
  end
end
