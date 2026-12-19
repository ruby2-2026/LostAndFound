class ConversationsController < ApplicationController
  before_action :set_item, only: %i[ new create ]
  before_action :set_conversation, only: :show
  rate_limit to: 10, within: 3.minutes, only: :create,
             with: -> { redirect_to items_path, alert: "チャットを開始できる回数を超えました。しばらく待ってからやり直してください。" }

  def index
    # ふだんは自分の会話だけ。管理者が管理者ページから開いたときだけ、すべての会話を出す
    @all = admin? && params[:all].present?
    @conversations = (@all ? Conversation.all : participant_conversations).includes(:item, :chat_messages).order(updated_at: :desc)
  end

  def new
    if (reason = cannot_start_chat_reason)
      redirect_to @item, alert: reason
      return
    end

    # 同じブラウザーで前に始めた会話があれば、新しく作らずにそこへ戻る
    if (conversation = my_conversation_for(@item))
      redirect_to conversation
      return
    end

    if @item.resolved?
      redirect_to @item, alert: "解決済みの投稿には新しいチャットを開始できません。"
      return
    end

    @message = ChatMessage.new
  end

  def create
    if (reason = cannot_start_chat_reason)
      redirect_to @item, alert: reason
      return
    end

    if @item.resolved?
      redirect_to @item, alert: "解決済みの投稿には新しいチャットを開始できません。"
      return
    end

    # 「連絡」を何度押しても会話が増えないよう、前に始めた会話があればそこに書き足す
    @conversation = my_conversation_for(@item) || @item.conversations.build
    @message = @conversation.chat_messages.build(message_params.merge(sender: "visitor"))

    if @message.valid?
      Conversation.transaction do
        @conversation.save!
        @message.save!
      end
      remember_guest_conversation(@conversation)
      redirect_to @conversation, notice: "チャットを開始しました。"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @item = @conversation.item
    @chat_messages = @conversation.chat_messages
    @message = ChatMessage.new
    @participant = participant_conversations.exists?(id: @conversation.id)
    # 会話を開いたら、この会話の「メッセージが届きました」は読んだことにする
    my_notifications.where(conversation_id: @conversation.id, kind: "message").mark_read! if @participant
  end

  private

    # 自分の投稿には「探している人」としてチャットできない。管理者は見るだけ
    def cannot_start_chat_reason
      return "自分の投稿にはチャットを開始できません。" if poster_browser?(@item)

      "管理者としてログインしている間は、チャットを開始できません。" if admin?
    end

    def set_item
      @item = Item.find(params.expect(:item_id))
    end

    def set_conversation
      @conversation = accessible_conversations.includes(:item, :chat_messages).find(params.expect(:id))
    end

    def message_params
      params.expect(chat_message: [ :body ])
    end
end
