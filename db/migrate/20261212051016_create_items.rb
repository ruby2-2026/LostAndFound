class CreateItems < ActiveRecord::Migration[8.1]
  def change
    create_table :items do |t|
      t.string :kind
      t.string :title
      t.string :category
      t.string :place
      t.date :occurred_on
      t.text :description
      t.boolean :resolved, default: false, null: false

      t.timestamps
    end
  end
end
