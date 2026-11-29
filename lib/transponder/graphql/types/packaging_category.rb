require 'freight_kit'

module Transponder
  module GraphQL
    module Types
      class PackagingCategory < BaseEnum
        description "See https://github.com/next-tms/freight_kit/blob/v#{FreightKit::VERSION}/lib/freight_kit/packaging.rb"

        FREIGHT_KIT_VALUES = FreightKit::Packaging::VALID_TYPES.uniq.map(&:to_s).freeze

        OTHER_VALUES = ['container_20ft', 'container_40ft', 'container_53ft', 'linear_ft', 'vehicle'].freeze

        (FREIGHT_KIT_VALUES + OTHER_VALUES).sort.each { |packaging| value packaging }
      end
    end
  end
end
