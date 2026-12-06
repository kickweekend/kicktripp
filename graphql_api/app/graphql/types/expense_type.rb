module Types
  class ExpenseType < BaseObject
    field :id, ID, null: false
    field :trip_id, ID, null: false
    field :activity_id, ID, null: true
    field :title, String, null: false
    field :category, String, null: false
    field :amount, String, null: false
    field :currency, String, null: false
    field :spent_on, GraphQL::Types::ISO8601Date, null: false
    field :created_at, GraphQL::Types::ISO8601DateTime, null: false
    field :updated_at, GraphQL::Types::ISO8601DateTime, null: false
    field :trip, Types::TripType, null: false
    def trip
      association(:trip)
    end
    field :activity, Types::ActivityType, null: true
    def activity
      activity = association(:activity)
      activity unless activity&.deleted?
    end
    def amount
      object.amount.to_s("F")
    end
  end
end
