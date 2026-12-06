module Types
  class UserType < BaseObject
    field :id, ID, null: false
    field :name, String, null: false
    field :email, String, null: false
    field :interests, String, null: false
    field :bio, String, null: true
    field :created_at, GraphQL::Types::ISO8601DateTime, null: false
    field :updated_at, GraphQL::Types::ISO8601DateTime, null: false
    field :trips, [Types::TripType], null: false, connection: false do
      argument :size, Integer, required: false, default_value: 15
    end
    def trips(size:)
      records = association(:trips).to_a.reject(&:deleted?)
      page(records, size)
    end
    field :participations, [Types::ParticipationType], null: false, connection: false do
      argument :size, Integer, required: false, default_value: 15
    end
    def participations(size:)
      records = association(:participations).to_a
      records = records.select { |p| !p.activity.deleted? && !p.activity.trip.deleted? }
      page(records, size)
    end
  end
end
