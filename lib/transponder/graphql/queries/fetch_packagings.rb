module Transponder
  module GraphQL
    module Queries
      class FetchPackagings < ::GraphQL::Schema::Resolver
        type [::Transponder::GraphQL::Types::PackagingType], null: false

        def resolve = ::Transponder::GraphQL::Types::PackagingCategory.values.values.map(&:value)
      end
    end
  end
end
