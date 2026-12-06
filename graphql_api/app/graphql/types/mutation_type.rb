module Types
  class MutationType < BaseObject
    field :create_user, mutation: Mutations::CreateUser
    field :create_trip, mutation: Mutations::CreateTrip
    field :create_destination, mutation: Mutations::CreateDestination
  end
end
