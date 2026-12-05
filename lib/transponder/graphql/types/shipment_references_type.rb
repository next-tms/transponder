module Transponder
  module GraphQL
    module Types
      # @note `object` is a `Hash{Symbol => Array<String>}` of the carrier's references by `FreightKit::Carrier::NUMBERS`
      #   label, or `:other`.
      class ShipmentReferencesType < BaseObject
        LABELS = %i[bol_number order_number other pickup_number po_number tracking_number].freeze

        field :bol_number, [String], null: false
        field :order_number, [String], null: false
        field :other, [String], null: false, description: 'Numbers whose carrier label has no equivalent'
        field :pickup_number, [String], null: false
        field :po_number, [String], null: false
        field :tracking_number, [String], null: false

        LABELS.each { |label| define_method(label) { object.fetch(label, []) } }
      end
    end
  end
end
