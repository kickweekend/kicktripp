module Mutations
  class CreateUser < BaseMutation
    argument :name, String, required: true
    argument :email, String, required: true
    argument :interests, String, required: false, default_value: ""
    argument :bio, String, required: false
    field :user, Types::UserType, null: true
    field :errors, [String], null: false
    def resolve(**attributes)
      user = User.new(attributes)
      user.save
      { user: user.persisted? ? user : nil, errors: user.errors.full_messages }
    end
  end
end
