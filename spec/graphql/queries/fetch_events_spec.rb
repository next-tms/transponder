RSpec.describe(Transponder::GraphQL::Queries::FetchEvents) do
  let(:query) { '{ fetchEvents { code } }' }
  let(:result) { Transponder::GraphQL::TransponderSchema.execute(query) }
  let(:codes) { result.dig('data', 'fetchEvents').pluck('code') }

  it 'returns every event in order' do
    expect(codes)
      .to(
        eq(
          [
            'ARRIVED_AT_TERMINAL',
            'DELAYED_DUE_TO_WEATHER',
            'DELIVERED',
            'DELIVERY_APPOINTMENT_SCHEDULED',
            'DEPARTED',
            'FOUND',
            'LOCATED',
            'LOST',
            'OUT_FOR_DELIVERY',
            'PENDING_DELIVERY_APPOINTMENT',
            'PICKED_UP',
            'PICKUP_DRIVER_ASSIGNED',
            'PICKUP_INFORMATION_RECEIVED_BY_CARRIER',
            'PICKUP_INFORMATION_SENT_TO_CARRIER',
            'PICKUP_SCHEDULED',
            'SAILED',
            'TRAILER_CLOSED',
            'TRAILER_UNLOADED'
          ]
        )
      )
  end
end
