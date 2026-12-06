module Types
  class ActivityType < BaseObject
    field :id, ID, null: false
    field :trip_id, ID, null: false
    field :place_id, ID, null: true
    field :title, String, null: false
    field :starts_at, GraphQL::Types::ISO8601DateTime, null: false
    field :ends_at, GraphQL::Types::ISO8601DateTime, null: false
    field :notes, String, null: true
    field :status, String, null: false
    field :deleted, Boolean, null: false
    field :created_at, GraphQL::Types::ISO8601DateTime, null: false
    field :updated_at, GraphQL::Types::ISO8601DateTime, null: false
    field :trip, Types::TripType, null: false
    def trip
      association(:trip)
    end
    field :place, Types::PlaceType, null: true
    def place
      association(:place)
    end
    field :expenses, [Types::ExpenseType], null: false, connection: false do
      argument :size, Integer, required: false, default_value: 15
    end
    def expenses(size:)
      records = association(:expenses).to_a
      page(records, size)
    end
    field :participations, [Types::ParticipationType], null: false, connection: false do
      argument :size, Integer, required: false, default_value: 15
    end
    def participations(size:)
      records = association(:participations).to_a
      page(records, size)
    end
  end
end
