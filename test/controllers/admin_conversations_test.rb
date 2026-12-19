require "test_helper"

class AdminConversationsTest < ActionDispatch::IntegrationTest
  setup do
    @conversation = items(:umbrella_lost).conversations.create!
    @conversation.chat_messages.create!(sender: "visitor", body: "この傘でしょうか？")
  end

  test "admin can see every conversation but cannot send messages" do
    post admin_login_url, params: { password: "test-admin-pass" }

    get conversations_url(all: 1)
    assert_response :success
    assert_select "#admin-all-conversations"
    assert_select "a[href=?]", conversation_path(@conversation)

    get conversation_url(@conversation)
    assert_response :success
    assert_select "#chat_messages", text: /この傘でしょうか？/
    assert_select "#admin-read-only"
    assert_select "#chat_messages[data-viewer=?]", "admin"
    assert_select "textarea[name='chat_message[body]']", count: 0

    assert_no_difference "ChatMessage.count" do
      post conversation_messages_url(@conversation), params: { chat_message: { body: "管理者です" } }
    end
    assert_response :not_found
  end

  test "people who are not admin still cannot see other conversations" do
    get conversations_url
    assert_select "a[href=?]", conversation_path(@conversation), count: 0
    get conversation_url(@conversation)
    assert_response :not_found
  end
end
