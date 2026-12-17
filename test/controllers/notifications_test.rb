require "test_helper"

class NotificationsTest < ActionDispatch::IntegrationTest
  setup do
    @item = items(:umbrella_lost)
  end

  def own(item)
    jar = ActionDispatch::Request.new(Rails.application.env_config.deep_dup).cookie_jar
    jar.signed[:owned_item_ids] = [ item.id ]
    cookies[:owned_item_ids] = jar[:owned_item_ids]
  end

  def summary
    get summary_notifications_url, as: :json
    response.parsed_body
  end

  test "a chat message notifies the poster, and opening the list marks it read" do
    post item_conversations_url(@item), params: { chat_message: { body: "この傘でしょうか？" } }
    conversation = Conversation.order(:id).last

    # 送った本人（連絡した人）には届かない
    assert_equal 0, summary["unread_count"]

    reset!
    own(@item)
    data = summary
    assert_equal 1, data["unread_count"]
    assert_match "この傘でしょうか？", data["latest"].first["message"]
    assert_equal conversation_path(conversation), data["latest"].first["url"]

    get notifications_url
    assert_select "#notifications .is-unread", 1
    assert_equal 0, summary["unread_count"]
  end

  test "the poster's reply notifies only the visitor, and opening the chat marks it read" do
    post item_conversations_url(@item), params: { chat_message: { body: "この傘でしょうか？" } }
    conversation = Conversation.order(:id).last
    conversation.chat_messages.create!(sender: "owner", body: "そうです！")

    data = summary
    assert_equal 1, data["unread_count"]
    assert_match "そうです！", data["latest"].first["message"]

    get conversation_url(conversation)
    assert_equal 0, summary["unread_count"]
  end

  test "resolving an item tells the people who chatted about it" do
    post item_conversations_url(@item), params: { chat_message: { body: "この傘でしょうか？" } }
    @item.update!(resolved: true)

    data = summary
    assert_equal 1, data["unread_count"]
    assert_match "見つかり、解決済み", data["latest"].first["message"]
  end

  test "a new post that looks like a match notifies the other side's poster" do
    own(@item)
    assert_difference -> { Notification.where(item: @item, kind: "match").count }, 1 do
      Item.create!(kind: "found", title: "青い折りたたみ傘", category: "傘", place: "図書館",
                   storage_place: "学生課", occurred_on: Date.current)
    end
    assert_match "候補になりそうな拾い物", summary["latest"].first["message"]
  end

  test "an unrelated post does not notify" do
    assert_no_difference -> { Notification.where(kind: "match").count } do
      Item.create!(kind: "found", title: "ノート", category: "教科書・ノート", place: "教室",
                   storage_place: "学生課", occurred_on: Date.current)
    end
  end

  test "sending a chat message from the chat page does not reload the page" do
    post item_conversations_url(@item), params: { chat_message: { body: "この傘でしょうか？" } }
    conversation = Conversation.order(:id).last

    post conversation_messages_url(conversation), params: { chat_message: { body: "続きです" } }, as: :turbo_stream
    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_match %(target="chat_messages"), response.body
    assert_match "続きです", response.body
  end

  test "cards without a photo get a same-size placeholder" do
    get items_url
    assert_select "##{ActionView::RecordIdentifier.dom_id(@item)} .tag-photo-none", text: "写真なし"
  end
end
