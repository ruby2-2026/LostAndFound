require "test_helper"

class ConversationsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @item = items(:umbrella_lost)
  end

  def own(item)
    jar = ActionDispatch::Request.new(Rails.application.env_config.deep_dup).cookie_jar
    jar.signed[:owned_item_ids] = [ item.id ]
    cookies[:owned_item_ids] = jar[:owned_item_ids]
  end

  test "visitor can start a chat and send another message in the same browser" do
    assert_difference "Conversation.count", 1 do
      assert_difference "ChatMessage.count", 1 do
        post item_conversations_url(@item), params: { chat_message: { body: "この傘でしょうか？" } }
      end
    end

    conversation = Conversation.order(:id).last
    assert_redirected_to conversation_url(conversation)
    # 統合テストでは署名付き Cookie を直接読めないので、Cookie が付いたことだけ確かめる（中身が正しいかは、このあと会話を開けることで確かめる）
    assert cookies[:guest_conversation_ids].present?

    follow_redirect!
    assert_response :success
    assert_select "#chat_messages", text: /この傘でしょうか？/

    assert_difference "ChatMessage.count", 1 do
      post conversation_messages_url(conversation), params: { chat_message: { body: "持ち手に白いテープがあります。" } }
    end
    assert_redirected_to conversation_url(conversation)
    assert_equal "visitor", conversation.chat_messages.order(:id).last.sender
  end

  test "post owner can read and reply to a visitor conversation" do
    conversation = @item.conversations.create!
    conversation.chat_messages.create!(sender: "visitor", body: "この傘でしょうか？")
    own(@item)

    get conversation_url(conversation)
    assert_response :success
    assert_select "#chat_messages", text: /この傘でしょうか？/

    post conversation_messages_url(conversation), params: { chat_message: { body: "学生課に届けました。" } }
    assert_redirected_to conversation_url(conversation)
    assert_equal "owner", conversation.chat_messages.order(:id).last.sender
  end

  test "a browser outside the conversation cannot read it or send a message" do
    conversation = @item.conversations.create!
    conversation.chat_messages.create!(sender: "visitor", body: "この傘でしょうか？")

    get conversation_url(conversation)
    assert_response :not_found

    assert_no_difference "ChatMessage.count" do
      post conversation_messages_url(conversation), params: { chat_message: { body: "不正な投稿" } }
    end
    assert_response :not_found
  end

  test "post owner cannot start a conversation on their own post" do
    own(@item)

    assert_no_difference "Conversation.count" do
      post item_conversations_url(@item), params: { chat_message: { body: "自分の投稿です" } }
    end

    assert_redirected_to item_url(@item)
  end
end
