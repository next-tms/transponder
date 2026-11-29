RSpec.describe(Transponder::GraphQL::Queries::FetchPackagings) do
  let(:query) { '{ fetchPackagings { code pallet } }' }
  let(:result) { Transponder::GraphQL::TransponderSchema.execute(query) }
  let(:packagings) { result.dig('data', 'fetchPackagings').index_by { |packaging| packaging['code'] } }

  it { expect(packagings.select { |_code, packaging| packaging['pallet'] }.keys).to(eq(['crate', 'drum', 'pallet', 'tote'])) }

  it 'returns every packaging' do
    expect(packagings.keys)
      .to(
        eq(
          [
            'box',
            'bundle',
            'container',
            'container_20ft',
            'container_40ft',
            'container_53ft',
            'crate',
            'cylinder',
            'drum',
            'linear_ft',
            'luggage',
            'pail',
            'pallet',
            'piece',
            'roll',
            'tote',
            'truckload',
            'vehicle'
          ]
        )
      )
  end
end
