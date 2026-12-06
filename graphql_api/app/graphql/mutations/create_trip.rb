module Mutations
  class CreateTrip < BaseMutation
    argument :user_id, ID, required: true
    argument :title, String, required: true
    argument :starts_on, GraphQL::Types::ISO8601Date, required: true
    argument :ends_on, GraphQL::Types::ISO8601Date, required: true
    argument :description, String, required: false
    argument :budget_amount, String, required: false, default_value: "0.00"
    argument :currency, String, required: false, default_value: "RUB"
    argument :time_zone, String, required: false, default_value: "UTC"
    field :trip, Types::TripType, null: true
    field :errors, [String], null: false
    def resolve(user_id:, **attributes)
      user = User.find(user_id)
      trip = user.trips.new(attributes)
      trip.save
      { trip: trip.persisted? ? trip : nil, errors: trip.errors.full_messages }
    end
  end
end
