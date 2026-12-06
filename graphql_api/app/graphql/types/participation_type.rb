module Types
  class ParticipationType < BaseObject
    field :id, ID, null: false
    field :user_id, ID, null: false
    field :activity_id, ID, null: false
    field :read, Boolean, null: false
    field :invited, Boolean, null: false
    field :created_at, GraphQL::Types::ISO8601DateTime, null: false
    field :updated_at, GraphQL::Types::ISO8601DateTime, null: false
    field :user, Types::UserType, null: false
    def user
      association(:user)
    end
    field :activity, Types::ActivityType, null: false
    def activity
      association(:activity)
    end
  end
end
