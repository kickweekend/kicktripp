class GraphqlController < ApplicationController
  class InvalidRequest < StandardError; end
  def execute
    query = params[:query]
    unless query.is_a?(String) && query.present?
      return render json: { errors: [{ message: "query must be a nonempty string" }] }, status: :bad_request
    end
    variables = prepare_variables(params[:variables])
    document = GraphQL.parse(query)
    operations = document.definitions.grep(GraphQL::Language::Nodes::OperationDefinition)
    selected = params[:operationName] ? operations.find { |op| op.name == params[:operationName] } : (operations.one? ? operations.first : nil)
    if request.get? && selected&.operation_type == "mutation"
      response.set_header("Allow", "POST")
      return render json: { errors: [{ message: "Mutations require POST" }] }, status: :method_not_allowed
    end
    result = KicktrippGraphqlSchema.execute(document: document, variables: variables, operation_name: params[:operationName])
    render json: result
  rescue JSON::ParserError, InvalidRequest, GraphQL::ParseError => error
    render json: { errors: [{ message: error.message }] }, status: :bad_request
  end

  private
  def prepare_variables(value)
    value = value.present? ? JSON.parse(value) : {} if value.is_a?(String)
    value = value.to_unsafe_h if value.is_a?(ActionController::Parameters)
    value = {} if value.nil?
    raise InvalidRequest, "variables must be a JSON object" unless value.is_a?(Hash)
    value
  end
end
