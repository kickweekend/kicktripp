module Types
  class BaseObject < GraphQL::Schema::Object
    field_class Types::BaseField

    def checked_size(size)
      unless (1..100).cover?(size)
        raise GraphQL::ExecutionError.new("size must be between 1 and 100", extensions: { code: "BAD_USER_INPUT" })
      end
      size
    end

    def association(name)
      dataloader.with(Sources::Association, name).load(object)
    end

    def page(records, size)
      records.sort_by(&:id).first(checked_size(size))
    end
  end
end
