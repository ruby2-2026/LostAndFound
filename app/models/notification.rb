class Notification < ApplicationRecord
  # owner: 投稿した人あて（item_id の投稿をしたブラウザー）
  # visitor: 連絡した人あて（conversation_id の会話を始めたブラウザー）
  AUDIENCES = %w[owner visitor].freeze
  # message: チャットが届いた / resolved: 解決済みになった / match: 候補になりそうな投稿が登録された
  KINDS = %w[message resolved match].freeze

  belongs_to :item
  belongs_to :conversation, optional: true
  belongs_to :related_item, class_name: "Item", optional: true

  validates :audience, inclusion: { in: AUDIENCES }
  validates :kind, inclusion: { in: KINDS }
  validates :message, presence: true

  scope :unread, -> { where(read_at: nil) }
  scope :recent, -> { order(created_at: :desc, id: :desc) }

  # このブラウザーあての通知
  def self.for_browser(owned_item_ids:, conversation_ids:)
    where(audience: "owner", item_id: owned_item_ids)
      .or(where(audience: "visitor", conversation_id: conversation_ids))
  end

  def self.mark_read!
    unread.update_all(read_at: Time.current)
  end

  def unread? = read_at.nil?
end
