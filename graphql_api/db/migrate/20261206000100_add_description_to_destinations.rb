class AddDescriptionToDestinations < ActiveRecord::Migration[8.1]
  def change
    add_column :destinations, :description, :text
  end
end
