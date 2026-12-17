class CreateNotifications < ActiveRecord::Migration[8.1]
  def change
    # ログインがないので、通知は「どの投稿の投稿者あて」か「どの会話の連絡した人あて」かで届け先を決める
    create_table :notifications do |t|
      t.references :item, null: false, foreign_key: true
      t.references :conversation, foreign_key: true
      t.references :related_item, foreign_key: { to_table: :items }
      t.string :audience, null: false
      t.string :kind, null: false
      t.string :message, null: false
      t.datetime :read_at
      t.timestamps
    end
    add_index :notifications, %i[audience item_id read_at]
    add_index :notifications, %i[audience conversation_id read_at]
  end
end
