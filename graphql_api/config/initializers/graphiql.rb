if Rails.env.development?
  GraphiQL::Rails.config.title = "kicktripp GraphQL"
  GraphiQL::Rails.config.csrf = false
  GraphiQL::Rails.config.initial_query = <<~GRAPHQL
    query {
      trips(size: 5) {
        id
        title
        user { name email }
        destinations { id city country }
      }
    }
  GRAPHQL
end
