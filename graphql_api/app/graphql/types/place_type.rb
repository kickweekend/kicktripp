module Types
  class PlaceType < BaseObject
    field :id, ID, null: false
    field :destination_id, ID, null: false
    field :name, String, null: false
    field :category, String, null: false
    field :address, String, null: true
    field :description, String, null: true
    field :created_at, GraphQL::Types::ISO8601DateTime, null: false
    field :updated_at, GraphQL::Types::ISO8601DateTime, null: false
    field :destination, Types::DestinationType, null: false
    def destination
      association(:destination)
    end
    field :activities, [Types::ActivityType], null: false, connection: false do
      argument :size, Integer, required: false, default_value: 15
    end
    def activities(size:)
      records = association(:activities).to_a.reject(&:deleted?)
      page(records, size)
    end
  end
end
