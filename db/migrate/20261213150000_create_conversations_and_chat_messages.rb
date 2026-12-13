class CreateConversationsAndChatMessages < ActiveRecord::Migration[8.1]
  def change
    create_table :conversations do |t|
      t.references :item, null: false, foreign_key: true

      t.timestamps
    end

    create_table :chat_messages do |t|
      t.references :conversation, null: false, foreign_key: true
      t.string :sender, null: false
      t.text :body, null: false

      t.timestamps
    end
  end
end
