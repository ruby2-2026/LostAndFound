class Conversation < ApplicationRecord
  belongs_to :item
  has_many :chat_messages, -> { order(:created_at, :id) }, dependent: :destroy
  has_many :notifications, dependent: :delete_all
end
