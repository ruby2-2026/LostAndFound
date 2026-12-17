class ChatMessage < ApplicationRecord
  SENDERS = %w[owner visitor].freeze

  belongs_to :conversation, touch: true

  validates :sender, inclusion: { in: SENDERS }
  validates :body, presence: true, length: { maximum: 1000 }

  after_create_commit :broadcast_message
  after_create_commit :notify_other_side

  private

    # 相手側に「チャットが届きました」と知らせる
    def notify_other_side
      item = conversation.item
      Notification.create!(
        item: item, conversation: conversation, kind: "message",
        audience: sender == "visitor" ? "owner" : "visitor",
        message: "「#{item.title}」のチャットにメッセージが届きました：#{body.squish.truncate(40)}"
      )
    end

    def broadcast_message
      broadcast_append_to conversation, target: "chat_messages",
                                    partial: "conversations/chat_message",
                                    locals: { message: self }
    end
end
