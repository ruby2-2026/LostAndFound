require "test_helper"

# 発表前に見つかった不具合（管理者ページ・チャット・一覧の並び順）の確認
class AdminChatFiltersTest < ActionDispatch::IntegrationTest
  setup do
    @item = items(:umbrella_lost)
  end

  def log_in
    post admin_login_url, params: { password: "test-admin-pass" }
  end

  test "editing from the admin page goes back to the admin page" do
    log_in
    get admin_items_url
    assert_select "a[href=?]", edit_item_path(@item, from: "admin")
    get edit_item_url(@item, from: "admin")
    assert_select "input[type=hidden][name=from][value=admin]"
    patch item_url(@item), params: { from: "admin", item: { title: "紺色の傘" } }
    assert_redirected_to admin_items_url
    assert_equal "紺色の傘", @item.reload.title
  end

  test "deleting from the admin page goes back to the admin page" do
    log_in
    assert_difference("Item.count", -1) { delete item_url(@item), params: { from: "admin" } }
    assert_redirected_to admin_items_url
  end

  test "admin cannot start a chat as someone looking for the item" do
    log_in
    get item_url(@item)
    assert_select "#admin-no-chat"
    assert_select "a[href=?]", new_item_conversation_path(@item), count: 0
    assert_no_difference("Conversation.count") do
      post item_conversations_url(@item), params: { chat_message: { body: "管理者です" } }
    end
    assert_redirected_to item_url(@item)
  end

  test "the chat list shows only my chats, even for admin, unless the admin asks for all" do
    other = @item.conversations.create!
    other.chat_messages.create!(sender: "visitor", body: "他の人の会話")
    log_in
    get conversations_url
    assert_select "a[href=?]", conversation_path(other), count: 0
    get conversations_url(all: 1)
    assert_select "#admin-all-conversations"
    assert_select "a[href=?]", conversation_path(other)
  end

  test "the list remembers the sort order and filters after leaving the page" do
    get items_url(sort: "oldest", kind: "lost")
    assert_response :success
    get item_url(@item)
    get items_url(back: 1)
    assert_redirected_to items_url(kind: "lost", sort: "oldest")
    get item_url(@item)
    assert_select "a[href=?]", items_path(back: 1)
    # 何も付けずに開いたときは、ふつうの一覧
    get root_url
    assert_response :success
    get items_url(reset: 1)
    assert_redirected_to items_url
    get items_url(back: 1)
    assert_redirected_to items_url
  end
end
