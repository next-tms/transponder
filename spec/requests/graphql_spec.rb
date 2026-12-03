RSpec.describe('POST /graphql') do
  let(:logged_errors) { [] }
  let(:params) { { query: '{ __typename }', variables: { carrier: { carrierCredentials: [{ password: 'saia-password', type: 'api' }] } } } }
  let(:raised_error) do
    request('/graphql', method: 'POST', input: params.to_json, 'CONTENT_TYPE' => 'application/json')
  rescue KeyError => e
    e
  end

  before do
    allow(Hanami.app['logger']).to(receive(:error).and_wrap_original do |original, *arguments, &block|
      logged_errors << [*arguments, block&.call].to_s
      original.call(*arguments, &block)
    end)
    allow(Transponder::GraphQL::TransponderSchema).to(receive(:execute).and_raise(KeyError))

    raised_error
  end

  it { expect(raised_error).to(be_a(KeyError)) }
  it { expect(logged_errors).to(be_present) }
  it { expect(logged_errors.join).not_to(include('saia-password')) }
end
