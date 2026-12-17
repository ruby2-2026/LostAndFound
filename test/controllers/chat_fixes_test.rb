require "test_helper"

class ChatFixesTest < ActionDispatch::IntegrationTest
  setup do
    @item = items(:umbrella_lost)
  end

  def own(item)
    jar = ActionDispatch::Request.new(Rails.application.env_config.deep_dup).cookie_jar
    jar.signed[:owned_item_ids] = [ item.id ]
    cookies[:owned_item_ids] = jar[:owned_item_ids]
  end

  test "starting a chat again from the same browser reuses the conversation" do
    post item_conversations_url(@item), params: { chat_message: { body: "この傘でしょうか？" } }
    conversation = Conversation.order(:id).last

    # 詳細ページには「続きを開く」が出て、新しく始めるリンクは出ない
    get item_url(@item)
    assert_select "#continue-chat-link[href=?]", conversation_path(conversation)
    assert_select "a[href=?]", new_item_conversation_path(@item), count: 0

    # 「連絡」の画面を開いても、前の会話に戻る
    get new_item_conversation_url(@item)
    assert_redirected_to conversation_url(conversation)

    # 送っても会話は増えず、前の会話に書き足される
    assert_no_difference "Conversation.count" do
      assert_difference "conversation.chat_messages.count", 1 do
        post item_conversations_url(@item), params: { chat_message: { body: "もう一度送ります" } }
      end
    end
    assert_redirected_to conversation_url(conversation)
  end

  test "chat page tells the browser whose messages are its own" do
    post item_conversations_url(@item), params: { chat_message: { body: "この傘でしょうか？" } }
    follow_redirect!
    assert_select "#chat_messages[data-viewer=?]", "visitor"
    assert_select "#chat_messages [data-sender=?]", "visitor"
  end

  test "post owner sees a link to the chats about their post" do
    conversation = @item.conversations.create!
    conversation.chat_messages.create!(sender: "visitor", body: "この傘でしょうか？")
    own(@item)

    get item_url(@item)
    assert_select "#item-chats-link", text: /1件/

    get conversation_url(conversation)
    assert_select "#chat_messages[data-viewer=?]", "owner"
  end
end
