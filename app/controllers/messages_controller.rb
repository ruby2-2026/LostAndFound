class MessagesController < ApplicationController
  before_action :set_conversation
  rate_limit to: 30, within: 3.minutes, only: :create,
             with: -> { redirect_to conversations_path, alert: "送信回数が多すぎます。しばらく待ってからやり直してください。" }

  def create
    sender = poster_browser?(@conversation.item) ? "owner" : "visitor"
    @message = @conversation.chat_messages.build(message_params.merge(sender: sender))

    if @message.save
      respond_to do |format|
        # 画面を開き直すと（特にスマホで）いちばん上に戻ってしまうので、送ったメッセージだけを書き足す。
        # 同じメッセージはリアルタイム配信でも届くが、Turbo は同じ id の要素を重ねて足さない
        format.turbo_stream do
          render turbo_stream: turbo_stream.append("chat_messages", partial: "conversations/chat_message",
                                                                    locals: { message: @message })
        end
        format.html { redirect_to @conversation, notice: "メッセージを送信しました。" }
      end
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
