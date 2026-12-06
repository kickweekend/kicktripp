class KicktrippGraphqlSchema < GraphQL::Schema
  query Types::QueryType
  mutation Types::MutationType
  use GraphQL::Dataloader
  max_depth 12, count_introspection_fields: false
  max_query_string_tokens 5000
  validate_max_errors 20

  rescue_from ActiveRecord::RecordNotFound do
    raise GraphQL::ExecutionError.new("Record not found", extensions: { code: "NOT_FOUND" })
  end
  rescue_from ActiveRecord::RecordNotUnique, ActiveRecord::InvalidForeignKey do
    raise GraphQL::ExecutionError.new("Data conflicts with existing records", extensions: { code: "VALIDATION_ERROR" })
  end
end
