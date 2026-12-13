require "test_helper"

class ItemsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @item = items(:umbrella_lost)
  end

  # この投稿を「自分が投稿したもの」として Cookie に入れる
  def own(item)
    jar = ActionDispatch::Request.new(Rails.application.env_config.deep_dup).cookie_jar
    jar.signed[:owned_item_ids] = [ item.id ]
    cookies[:owned_item_ids] = jar[:owned_item_ids]
  end

  test "root shows the list" do
    get root_url
    assert_response :success
    assert_select ".tag-title", text: @item.title
    assert_select ".tag-title", text: items(:old_wallet).title, count: 0
  end

  test "list is split into pages of 12" do
    13.times { |i| Item.create!(kind: "found", storage_place: "学生課", title: "テスト#{i}", category: "その他", place: "教室", occurred_on: Date.current) }
    total = Item.unresolved.count

    get items_url
    assert_select ".tag-card", 12
    assert_select "p", text: /#{total}件/
    assert_select ".pagination .page-link", text: "2"

    get items_url(page: 2)
    assert_select ".tag-card", total - 12

    get items_url(page: 99)
    assert_response :success
    assert_select ".tag-card", total - 12
  end

  test "search by keyword" do
    get items_url, params: { q: "自転車" }
    assert_response :success
    assert_select ".tag-title", text: "自転車の鍵"
    assert_select ".tag-title", text: @item.title, count: 0
  end

  test "navigation highlights the current page" do
    get admin_login_url
    assert_select ".navbar a.active[aria-current=page]", text: "管理者ログイン"
    assert_select ".navbar a.active", count: 1

    get root_url
    assert_select ".navbar a.active", text: "一覧・検索"
  end

  test "new presets the kind" do
    get new_item_url(kind: "found")
    assert_response :success
    assert_select "input[type=radio][value=found][checked]"
  end

  test "create with photo" do
    assert_difference("Item.count") do
      post items_url, params: { item: { kind: "found", storage_place: "学生課", title: "シルバーのペン", category: "文房具", place: "教室 3-1", occurred_on: Date.current, description: "キャップ付き", storage_place: "学生課", photo: fixture_file_upload("photo.png", "image/png") } }
    end
    item = Item.order(:created_at).last
    assert item.photo.attached?
    assert_redirected_to item_url(item)
  end

  test "the person who posted can edit right after posting" do
    post items_url, params: { item: { kind: "lost", title: "緑の筆箱", category: "文房具", place: "教室 2-1", occurred_on: Date.current } }
    item = Item.order(:created_at).last
    get edit_item_url(item)
    assert_response :success
    get item_url(item)
    assert_select "#item-actions .btn", text: "編集"
  end

  test "others cannot edit, delete or resolve" do
    get item_url(@item)
    assert_select "#item-actions .btn", count: 0

    get edit_item_url(@item)
    assert_redirected_to item_url(@item)
    patch item_url(@item), params: { item: { title: "いたずら" } }
    assert_redirected_to item_url(@item)
    assert_not_equal "いたずら", @item.reload.title
    assert_no_difference("Item.count") { delete item_url(@item) }
    patch resolve_item_url(@item)
    assert_not @item.reload.resolved?
  end

  test "list and detail use resized photos" do
    post items_url, params: { item: { kind: "found", storage_place: "学生課", title: "シルバーのペン", category: "文房具", place: "教室 3-1", occurred_on: Date.current, photo: fixture_file_upload("photo.png", "image/png") } }
    item = Item.order(:created_at).last

    get items_url
    assert_select "##{ActionView::RecordIdentifier.dom_id(item)} img[src*='/representations/'][loading=lazy]"
    get item_url(item)
    assert_select "img[src*='/representations/']"
  end

  test "invalid item is not created" do
    assert_no_difference("Item.count") do
      post items_url, params: { item: { kind: "lost", title: "", category: "傘", place: "", occurred_on: Date.current } }
    end
    assert_response 422
    assert_select ".alert-danger"
  end

  test "future date is rejected" do
    assert_no_difference("Item.count") do
      post items_url, params: { item: { kind: "lost", title: "赤い水筒", category: "水筒・弁当箱", place: "体育館", occurred_on: Date.current + 3 } }
    end
    assert_response 422
    assert_select ".alert-danger li", text: /未来の日付/
  end

  test "show, edit and update" do
    own(@item)
    get item_url(@item)
    assert_response :success
    get edit_item_url(@item)
    assert_response :success
    patch item_url(@item), params: { item: { title: "紺色の傘" } }
    assert_redirected_to item_url(@item)
    assert_equal "紺色の傘", @item.reload.title
  end

  test "destroy" do
    own(@item)
    assert_difference("Item.count", -1) do
      delete item_url(@item)
    end
    assert_redirected_to items_url
  end

  test "show lists match candidates" do
    get item_url(@item)
    assert_select "#matches .tag-title", text: items(:umbrella_found).title
    assert_select "#matches .tag-title", text: items(:key_found).title, count: 0
  end

  test "resolve marks the item as resolved" do
    own(@item)
    patch resolve_item_url(@item)
    assert_redirected_to item_url(@item)
    assert @item.reload.resolved?
  end

  test "found item needs a storage place" do
    assert_no_difference("Item.count") do
      post items_url, params: { item: { kind: "found", title: "黒い傘", category: "傘", place: "体育館", occurred_on: Date.current } }
    end
    assert_response 422
  end

  test "list and detail show the storage place" do
    get items_url
    assert_select ".tag-card", text: /保管場所：学生課/
    get item_url(items(:umbrella_found))
    assert_select "dd", text: "学生課"
  end

  test "list can be sorted by report order" do
    get items_url(sort: "oldest")
    assert_response :success
    assert_select "select[name=sort] option[selected][value=oldest]"
  end
end
