class MessagesController < ApplicationController
  before_action :set_conversation
  rate_limit to: 30, within: 3.minutes, only: :create,
             with: -> { redirect_to conversations_path, alert: "送信回数が多すぎます。しばらく待ってからやり直してください。" }

  def create
    sender = poster_browser?(@conversation.item) ? "owner" : "visitor"
    @message = @conversation.chat_messages.build(message_params.merge(sender: sender))

    if @message.save
      redirect_to @conversation, notice: "メッセージを送信しました。"
    else
      @item = @conversation.item
      @chat_messages = @conversation.chat_messages.reject(&:new_record?)
      @participant = true
      render "conversations/show", status: :unprocessable_entity
    end
  end

  private

    def set_conversation
      # 送信できるのは会話に参加している人だけ。管理者は見るだけ
      @conversation = participant_conversations.includes(:item).find(params.expect(:conversation_id))
    end

    def message_params
      params.expect(chat_message: [ :body ])
    end
end
