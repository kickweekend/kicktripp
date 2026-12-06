module Mutations
  class CreateDestination < BaseMutation
    argument :trip_id, ID, required: true
    argument :country, String, required: true
    argument :city, String, required: true
    argument :arrival_on, GraphQL::Types::ISO8601Date, required: true
    argument :departure_on, GraphQL::Types::ISO8601Date, required: true
    argument :position, Integer, required: false, default_value: 0
    argument :description, String, required: false
    field :destination, Types::DestinationType, null: true
    field :errors, [String], null: false
    def resolve(trip_id:, **attributes)
      trip = Trip.visible.find(trip_id)
      destination = trip.destinations.new(attributes)
      destination.save
      { destination: destination.persisted? ? destination : nil, errors: destination.errors.full_messages }
    end
  end
end
