module Sources
  # Один preload на группу объектов вместо SQL-запроса для каждого родителя.
  class Association < GraphQL::Dataloader::Source
    def initialize(name)
      @name = name
    end
    def fetch(records)
      nested = @name == :participations ? { participations: { activity: :trip } } : @name
      ActiveRecord::Associations::Preloader.new(records: records, associations: nested).call
      records.map { |record| record.public_send(@name) }
    end
  end
end
