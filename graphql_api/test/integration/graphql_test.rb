require "test_helper"

class GraphqlTest < ActionDispatch::IntegrationTest
  setup { create_plan }

  def execute(query, variables = {})
    post "/graphql", params: { query: query, variables: variables }, as: :json
    assert_response :ok
    response.parsed_body
  end

  test "testField works with GET and POST without data selection" do
    assert_equal "Hello World!", execute("{ testField }").dig("data", "testField")
    get "/graphql", params: { query: "{ testField }" }
    assert_response :ok
    assert_equal "Hello World!", response.parsed_body.dig("data", "testField")
  end

  test "lists nested associations aliases and arguments" do
    query = <<~GRAPHQL
      query($size: Int!) {
        journeys: trips(size: $size, city: "tok") {
          id title budgetAmount currency spentAmount remainingAmount
          user { id name email }
          destinations(size: 1) { id city country places { id name } }
          activities { id title startsAt place { name } participations { user { name } } }
          expenses { id title amount currency }
        }
      }
    GRAPHQL
    result = execute(query, { size: 1 })
    assert_nil result["errors"], result.inspect
    trip = result.fetch("data").fetch("journeys").sole
    assert_equal @trip.id.to_s, trip["id"]
    assert_equal "Tokyo", trip.dig("destinations", 0, "city")
    assert_equal "Museum", trip.dig("activities", 0, "place", "name")
    assert_equal "10000.0", trip["budgetAmount"]
    assert_equal "0.0", trip["spentAmount"]
    assert_equal "Alex", trip.dig("user", "name")
  end

  test "single records and all entity lists" do
    result = execute("query($id: ID!) { trip(id: $id) { title } users { id } destinations { id } places { id } activities { id } expenses { id } participations { id } }", { id: @trip.id })
    assert_nil result["errors"]
    assert_equal "Japan", result.dig("data", "trip", "title")
    assert_equal 2, result.dig("data", "users").length
    result = execute("query($id: ID!) { destination(id: $id) { city trip { id } } }", { id: @destination.id })
    assert_equal "Tokyo", result.dig("data", "destination", "city")
  end

  test "missing record and schema errors return GraphQL errors" do
    result = execute('{ trip(id: "999999999") { id } }')
    assert_nil result.dig("data", "trip")
    assert_equal "NOT_FOUND", result.dig("errors", 0, "extensions", "code")
    result = execute("{ trips { missingField } }")
    assert result["errors"].any?
    assert_nil result["data"]
    result = execute("{ trips(size: 0) { id } }")
    assert_equal "BAD_USER_INPUT", result.dig("errors", 0, "extensions", "code")
    result = execute("{ trips(title: \"not present\") { id } }")
    assert_equal [], result.dig("data", "trips")
  end

  test "create user then trip then destination and verify with REST" do
    user_result = execute('mutation { createUser(input: {name: "New", email: "NEW@example.test", interests: "walking", bio: "Profile"}) { user { id email } errors } }')
    user_id = user_result.dig("data", "createUser", "user", "id")
    assert_equal "new@example.test", user_result.dig("data", "createUser", "user", "email")
    query = <<~GRAPHQL
      mutation($userId: ID!) {
        createTrip(input: {userId: $userId, title: "GraphQL trip", startsOn: "2027-06-01", endsOn: "2027-06-05", currency: "RUB", budgetAmount: "15000.25", timeZone: "Europe/Moscow"}) {
          trip { id title budgetAmount } errors
        }
      }
    GRAPHQL
    result = execute(query, { userId: user_id })
    assert_equal [], result.dig("data", "createTrip", "errors"), result.inspect
    id = result.dig("data", "createTrip", "trip", "id")
    assert_equal "15000.25", result.dig("data", "createTrip", "trip", "budgetAmount")
    result = execute('mutation($tripId: ID!) { createDestination(input: {tripId: $tripId, country: "Russia", city: "Kazan", arrivalOn: "2027-06-01", departureOn: "2027-06-05", description: "City walk"}) { destination { id city description trip { id } } errors } }', { tripId: id })
    assert_equal [], result.dig("data", "createDestination", "errors"), result.inspect
    assert_equal "City walk", result.dig("data", "createDestination", "destination", "description")
    assert_equal 1, Trip.find(id).destinations.count
    get "/api/v1/trips/#{id}"
    assert_response :ok
    assert_equal "GraphQL trip", response.parsed_body["title"]
  end

  test "mutations return validation errors without saving invalid records" do
    count = User.count
    result = execute('mutation { createUser(input: {name: "Bad", email: "bad"}) { user { id } errors } }')
    assert_nil result.dig("data", "createUser", "user")
    assert result.dig("data", "createUser", "errors").any?
    assert_equal count, User.count
    result = execute('mutation($id: ID!) { createTrip(input: {userId: $id, title: "Bad", startsOn: "2027-06-05", endsOn: "2027-06-01", budgetAmount: "-1"}) { trip { id } errors } }', { id: @owner.id })
    assert_nil result.dig("data", "createTrip", "trip")
    assert result.dig("data", "createTrip", "errors").any?
    result = execute('mutation($id: ID!) { createDestination(input: {tripId: $id, country: "X", city: "X", arrivalOn: "2030-01-01", departureOn: "2030-01-02"}) { destination { id } errors } }', { id: @trip.id })
    assert_nil result.dig("data", "createDestination", "destination")
    assert result.dig("data", "createDestination", "errors").any?
  end

  test "deleted trips hide graph data and cannot accept destinations" do
    @trip.update!(deleted: true)
    result = execute("{ trips { id } destinations { id } activities { id } places { id } participations { id } }")
    assert result.fetch("data").values.all?(&:empty?)
    result = execute('mutation($id: ID!) { createDestination(input: {tripId: $id, city: "X", country: "X", arrivalOn: "2027-04-02", departureOn: "2027-04-03"}) { destination { id } errors } }', { id: @trip.id })
    assert_equal "NOT_FOUND", result.dig("errors", 0, "extensions", "code")
  end

  test "GET mutation cannot change database" do
    count = User.count
    get "/graphql", params: { query: 'mutation { createUser(input: {name: "Forbidden", email: "forbidden@example.test"}) { user { id } errors } }' }
    assert_response :method_not_allowed
    assert_equal count, User.count
  end

  test "operationName and variables parsing" do
    query = 'query One { testField } query Two($id: ID!) { trip(id: $id) { id } }'
    post "/graphql", params: { query: query, operationName: "Two", variables: { id: @trip.id }.to_json }, as: :json
    assert_response :ok
    assert_equal @trip.id.to_s, response.parsed_body.dig("data", "trip", "id")
    [[], "[]", "{broken"].each do |variables|
      post "/graphql", params: { query: "{ testField }", variables: variables }, as: :json
      assert_response :bad_request
    end
    post "/graphql", params: {}, as: :json
    assert_response :bad_request
    post "/graphql", params: { query: "{ broken" }, as: :json
    assert_response :bad_request
  end

  test "batch loading keeps query count constant as parent list grows" do
    query = "{ trips(size: 100) { id user { id } destinations { id places { id } } activities { id } expenses { id } } }"
    capture = lambda do
      sql = []
      callback = ->(_name, _start, _finish, _id, event) { sql << event[:sql] if event[:sql].match?(/\ASELECT/i) && event[:name] != "SCHEMA" }
      ActiveSupport::Notifications.subscribed(callback, "sql.active_record") do
        result = execute(query)
        assert_nil result["errors"]
      end
      sql.length
    end
    initial = capture.call
    5.times do |i|
      trip = @owner.trips.create!(title: "Extra #{i}", starts_on: @trip.starts_on, ends_on: @trip.ends_on)
      trip.destinations.create!(city: "City #{i}", country: "X", arrival_on: trip.starts_on, departure_on: trip.ends_on)
    end
    assert_equal initial, capture.call, "SQL query count grew with parent objects"
  end
test "standard GraphiQL introspection is not blocked by data depth limit" do
  result = execute(GraphQL::Introspection::INTROSPECTION_QUERY)
  assert_nil result["errors"], result.inspect
  assert_equal "Query", result.dig("data", "__schema", "queryType", "name")
end

end
