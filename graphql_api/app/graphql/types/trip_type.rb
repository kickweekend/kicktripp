module Types
  class TripType < BaseObject
    field :id, ID, null: false
    field :user_id, ID, null: false
    field :title, String, null: false
    field :description, String, null: true
    field :starts_on, GraphQL::Types::ISO8601Date, null: false
    field :ends_on, GraphQL::Types::ISO8601Date, null: false
    field :budget_amount, String, null: false
    field :currency, String, null: false
    field :time_zone, String, null: false
    field :deleted, Boolean, null: false
    field :created_at, GraphQL::Types::ISO8601DateTime, null: false
    field :updated_at, GraphQL::Types::ISO8601DateTime, null: false
    field :user, Types::UserType, null: false
    def user
      association(:user)
    end
    field :destinations, [Types::DestinationType], null: false, connection: false do
      argument :size, Integer, required: false, default_value: 15
    end
    def destinations(size:)
      records = association(:destinations).to_a
      page(records, size)
    end
    field :activities, [Types::ActivityType], null: false, connection: false do
      argument :size, Integer, required: false, default_value: 15
    end
    def activities(size:)
      records = association(:activities).to_a.reject(&:deleted?)
      page(records, size)
    end
    field :expenses, [Types::ExpenseType], null: false, connection: false do
      argument :size, Integer, required: false, default_value: 15
    end
    def expenses(size:)
      records = association(:expenses).to_a
      page(records, size)
    end
    def budget_amount
      object.budget_amount.to_s("F")
    end
    field :spent_amount, String, null: false
    field :remaining_amount, String, null: false
    def spent_amount
      association(:expenses).sum(&:amount).to_d.to_s("F")
    end
    def remaining_amount
      (object.budget_amount - association(:expenses).sum(&:amount)).to_s("F")
    end
  end
end
