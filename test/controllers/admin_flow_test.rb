require "test_helper"

class AdminFlowTest < ActionDispatch::IntegrationTest
  def log_in(password = "test-admin-pass")
    post admin_login_url, params: { password: password }
  end

  test "wrong password does not log in" do
    log_in("wrong")
    assert_response :unprocessable_entity
    get admin_items_url
    assert_redirected_to admin_login_url
  end

  test "admin sees every item, including resolved ones" do
    log_in
    assert_redirected_to admin_items_url
    get admin_items_url
    assert_response :success
    assert_select "td a", text: items(:old_wallet).title
    assert_select "td", text: "学生課"
  end

  test "admin can edit, resolve and delete anyone's item" do
    item = items(:umbrella_lost)
    log_in
    get item_url(item)
    assert_select "#item-actions .btn", text: "編集"
    patch item_url(item), params: { item: { title: "紺色の傘" } }
    assert_equal "紺色の傘", item.reload.title
    patch resolve_item_url(item)
    assert item.reload.resolved?
    assert_difference("Item.count", -1) { delete item_url(item) }
  end

  test "admin can resolve an item right from the admin page" do
    item = items(:umbrella_lost)
    log_in
    get admin_items_url
    assert_select "##{ActionView::RecordIdentifier.dom_id(item)} button", text: "解決"
    patch resolve_item_url(item, from: "admin")
    assert_redirected_to admin_items_url
    assert item.reload.resolved?
    follow_redirect!
    assert_select "##{ActionView::RecordIdentifier.dom_id(item)} button", text: "解決", count: 0
  end

  test "people who are not admin are not sent to the admin page" do
    item = items(:umbrella_lost)
    patch resolve_item_url(item, from: "admin")
    assert_redirected_to item_url(item)
    assert_not item.reload.resolved?
  end

  test "after logout the admin rights are gone" do
    log_in
    delete admin_logout_url
    patch item_url(items(:umbrella_lost)), params: { item: { title: "いたずら" } }
    assert_not_equal "いたずら", items(:umbrella_lost).reload.title
    get admin_items_url
    assert_redirected_to admin_login_url
  end

  test "admin can change the password" do
    log_in
    patch admin_password_url, params: { current_password: "wrong", admin: { password: "newpass123", password_confirmation: "newpass123" } }
    assert_response :unprocessable_entity
    patch admin_password_url, params: { current_password: "test-admin-pass", admin: { password: "newpass123", password_confirmation: "newpass123" } }
    assert_redirected_to admin_items_url
    assert admins(:admin).reload.authenticate("newpass123")
  end
end
