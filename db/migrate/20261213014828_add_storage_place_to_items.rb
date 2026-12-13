class AddStoragePlaceToItems < ActiveRecord::Migration[8.1]
  def change
    add_column :items, :storage_place, :string
  end
end
