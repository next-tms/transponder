require 'sentry/test_helper'

RSpec.describe('Sentry') do
  include Sentry::TestHelper

  let(:error_message) { 'Carrier said: api_key=host-api-key password: "saia-password"' }
  let(:exception_value) { last_sentry_event.exception.values.last.value }
  let(:params) { { query: '{ __typename }' } }

  before do
    Hanami.app.start(:sentry)
    setup_sentry_test

    stub_const('ENV', ENV.to_h.merge('FREIGHT_KIT_CARRIER_SAIA_PROVIDER_API_KEY' => 'host-api-key'))
    allow(Transponder::GraphQL::TransponderSchema).to(receive(:execute).and_raise(KeyError, error_message))

    request('/graphql', method: 'POST', input: params.to_json, 'CONTENT_TYPE' => 'application/json')
  rescue KeyError
    nil
  end

  after { teardown_sentry_test }

  it { expect(sentry_events.size).to(eq(1)) }
  it { expect(exception_value).to(include('Carrier said')) }
  it { expect(exception_value).not_to(include('host-api-key')) }
  it { expect(exception_value).not_to(include('saia-password')) }
end
