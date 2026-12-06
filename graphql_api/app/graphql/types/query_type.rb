module Types
  class QueryType < BaseObject
    field :test_field, String, null: false
    def test_field = "Hello World!"

    field :users, [Types::UserType], null: false, connection: false do
      argument :size, Integer, required: false, default_value: 15
    end
    def users(size:)
      scope = User.all
      scope.order(:id).limit(checked_size(size))
    end
    field :user, Types::UserType, null: true do
      argument :id, ID, required: true
    end
    def user(id:)
      (User.all).find(id)
    end

    field :trips, [Types::TripType], null: false, connection: false do
      argument :size, Integer, required: false, default_value: 15
      argument :title, String, required: false
      argument :city, String, required: false
    end
    def trips(size:, title: nil, city: nil)
      scope = Trip.visible
      scope = scope.where("trips.title ILIKE ?", "%#{ActiveRecord::Base.sanitize_sql_like(title)}%") if title.present?
      scope = scope.joins(:destinations).where("destinations.city ILIKE ?", "%#{ActiveRecord::Base.sanitize_sql_like(city)}%").distinct if city.present?
      scope.order(:id).limit(checked_size(size))
    end
    field :trip, Types::TripType, null: true do
      argument :id, ID, required: true
    end
    def trip(id:)
      (Trip.visible).find(id)
    end

    field :destinations, [Types::DestinationType], null: false, connection: false do
      argument :size, Integer, required: false, default_value: 15
    end
    def destinations(size:)
      scope = Destination.joins(:trip).where(trips: { deleted: false })
      scope.order(:id).limit(checked_size(size))
    end
    field :destination, Types::DestinationType, null: true do
      argument :id, ID, required: true
    end
    def destination(id:)
      (Destination.joins(:trip).where(trips: { deleted: false })).find(id)
    end

    field :places, [Types::PlaceType], null: false, connection: false do
      argument :size, Integer, required: false, default_value: 15
    end
    def places(size:)
      scope = Place.joins(destination: :trip).where(trips: { deleted: false })
      scope.order(:id).limit(checked_size(size))
    end
    field :place, Types::PlaceType, null: true do
      argument :id, ID, required: true
    end
    def place(id:)
      (Place.joins(destination: :trip).where(trips: { deleted: false })).find(id)
    end

    field :activities, [Types::ActivityType], null: false, connection: false do
      argument :size, Integer, required: false, default_value: 15
    end
    def activities(size:)
      scope = Activity.visible.joins(:trip).where(trips: { deleted: false })
      scope.order(:id).limit(checked_size(size))
    end
    field :activity, Types::ActivityType, null: true do
      argument :id, ID, required: true
    end
    def activity(id:)
      (Activity.visible.joins(:trip).where(trips: { deleted: false })).find(id)
    end

    field :expenses, [Types::ExpenseType], null: false, connection: false do
      argument :size, Integer, required: false, default_value: 15
    end
    def expenses(size:)
      scope = Expense.joins(:trip).where(trips: { deleted: false })
      scope.order(:id).limit(checked_size(size))
    end
    field :expense, Types::ExpenseType, null: true do
      argument :id, ID, required: true
    end
    def expense(id:)
      (Expense.joins(:trip).where(trips: { deleted: false })).find(id)
    end

    field :participations, [Types::ParticipationType], null: false, connection: false do
      argument :size, Integer, required: false, default_value: 15
    end
    def participations(size:)
      scope = Participation.visible
      scope.order(:id).limit(checked_size(size))
    end
    field :participation, Types::ParticipationType, null: true do
      argument :id, ID, required: true
    end
    def participation(id:)
      (Participation.visible).find(id)
    end
  end
end
