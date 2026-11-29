require 'freight_kit'

module Transponder
  module GraphQL
    module Types
      class PackagingType < BaseObject
        field :code, Types::PackagingCategory, null: false
        field :pallet, Boolean, null: false, description: 'Whether the packaging takes a pallet position.'

        # @note `object` is a `PackagingCategory` value, such as "pallet" or "container_20ft".
        def code = object

        def pallet = FreightKit::Packaging::PALLET_TYPES.include?(object.to_sym)
      end
    end
  end
end
