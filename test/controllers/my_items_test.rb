require "test_helper"

# 自分が登録した物は、一覧の札や「自分の投稿」からすぐ削除できる
class MyItemsTest < ActionDispatch::IntegrationTest
  def register(title)
    post items_url, params: { item: { kind: "lost", title: title, category: "文房具", place: "教室", occurred_on: Date.current } }
    Item.order(:id).last
  end

  test "the poster can delete their own item from the list" do
    mine = register("テスト消しゴム")
    get items_url
    assert_select "##{ActionView::RecordIdentifier.dom_id(mine)} .tag-owner-actions button", text: "削除"
    assert_select "##{ActionView::RecordIdentifier.dom_id(items(:umbrella_lost))} .tag-owner-actions", count: 0
    assert_difference("Item.count", -1) { delete item_url(mine) }
  end

  test "my items page shows only what this browser registered" do
    mine = register("テスト定規")
    get items_url(mine: 1)
    assert_select "h1", text: "自分の投稿"
    assert_select "a", text: mine.title
    assert_select "a", text: items(:umbrella_lost).title, count: 0
  end

  test "other people cannot delete someone else's item" do
    item = items(:umbrella_lost)
    assert_no_difference("Item.count") { delete item_url(item) }
    assert_redirected_to item_url(item)
  end
end
