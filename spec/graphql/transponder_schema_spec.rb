RSpec.describe(Transponder::GraphQL::TransponderSchema) do
  it { expect { described_class.to_definition }.not_to(raise_error) }
  it { expect { described_class.to_json }.not_to(raise_error) }
end
