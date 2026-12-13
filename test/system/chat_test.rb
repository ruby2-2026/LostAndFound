require "application_system_test_case"

class ChatTest < ApplicationSystemTestCase
  test "pressing Enter sends the message" do
    visit item_path(items(:umbrella_lost))
    click_link "投稿者にチャットで連絡"
    find("textarea[name='chat_message[body]']").send_keys("この傘でしょうか？", :enter)
    assert_text "チャットを開始しました"

    find("textarea[name='chat_message[body]']").send_keys("持ち手に白いテープがあります", :enter)
    within "#chat_messages" do
      assert_text "持ち手に白いテープがあります"
    end
  end
end
