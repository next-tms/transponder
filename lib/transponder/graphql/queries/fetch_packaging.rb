module Transponder
  module GraphQL
    module Queries
      class FetchPackaging < ::GraphQL::Schema::Resolver
        type ::Transponder::GraphQL::Types::PackagingType, null: false

        argument :code, ::Transponder::GraphQL::Types::PackagingCategory, required: true

        def resolve(code:) = code
      end
    end
  end
end
