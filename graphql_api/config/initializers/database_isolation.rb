# У самостоятельного GraphQL-проекта своя схема и собственные базы.
Rails.application.config.after_initialize do
  if Rails.env.development? || Rails.env.test?
    databases = ActiveRecord::Base.configurations.configs_for(env_name: Rails.env)
    unless databases.all? { |config| config.database.start_with?("kicktripp_graphql_") }
      raise "GraphQL project must use kicktripp_graphql_* databases"
    end
    if ENV.fetch("GRAPHQL_DEVELOPMENT_DATABASE", "kicktripp_graphql_development") == ENV.fetch("GRAPHQL_TEST_DATABASE", "kicktripp_graphql_test")
      raise "Development and test databases must be different"
    end
  end
end
