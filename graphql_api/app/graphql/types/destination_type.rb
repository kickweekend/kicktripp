module Types
  class DestinationType < BaseObject
    field :id, ID, null: false
    field :trip_id, ID, null: false
    field :country, String, null: false
    field :city, String, null: false
    field :arrival_on, GraphQL::Types::ISO8601Date, null: false
    field :departure_on, GraphQL::Types::ISO8601Date, null: false
    field :position, Int, null: false
    field :description, String, null: true
    field :created_at, GraphQL::Types::ISO8601DateTime, null: false
    field :updated_at, GraphQL::Types::ISO8601DateTime, null: false
    field :trip, Types::TripType, null: false
    def trip
      association(:trip)
    end
    field :places, [Types::PlaceType], null: false, connection: false do
      argument :size, Integer, required: false, default_value: 15
    end
    def places(size:)
      records = association(:places).to_a
      page(records, size)
    end
  end
end
