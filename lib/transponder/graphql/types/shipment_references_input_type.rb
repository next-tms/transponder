module Transponder
  module GraphQL
    module Types
      # Our numbers for a shipment, by kind. Becomes the `references` hash of `FreightKit::Carrier#find_shipment`.
      class ShipmentReferencesInputType < ::GraphQL::Schema::InputObject
        argument :bol_number, [String], required: false
        argument :order_number, [String], required: false
        argument :pickup_number, [String], required: false
        argument :po_number, [String], required: false
        argument :tracking_number, [String], required: false
        argument :unlabeled, [String], required: false, description: 'Numbers of an unknown kind'

        def prepare = to_h.transform_keys { |key| key == :unlabeled ? nil : key }
      end
    end
  end
end
