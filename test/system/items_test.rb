require "application_system_test_case"

class ItemsTest < ApplicationSystemTestCase
  test "storage place is hidden for lost items and cleared when changing back" do
    visit new_item_path(kind: "lost")

    assert_selector "[data-item-form-target='storagePlace'][hidden]", visible: :hidden

    choose "拾いました"
    assert_selector "[data-item-form-target='storagePlace']:not([hidden])"
    fill_in "現在の保管場所", with: "学生課"

    choose "探しています"
    assert_selector "[data-item-form-target='storagePlace'][hidden]", visible: :hidden
    # value 属性ではなく、入力欄の今の中身が空になったかを見る
    assert_field "item[storage_place]", with: "", visible: :all
  end

  test "registering a found item shows the matching lost item" do
    visit root_path
    click_link "「拾いました」を登録"
    fill_in "品名", with: "青い折りたたみ傘"
    select "傘", from: "種類"
    fill_in "場所", with: "図書館 2階"
    fill_in "現在の保管場所", with: "学生課"
    fill_in "特徴", with: "持ち手に白いテープ"
    attach_file "写真", Rails.root.join("test/fixtures/files/photo.png")
    click_button "登録する"

    assert_text "登録しました"
    within "#matches" do
      assert_text items(:umbrella_lost).title
    end
  end

  test "searching by keyword" do
    visit root_path
    fill_in "q", with: "自転車"
    click_button "検索"

    assert_text "自転車の鍵"
    assert_no_text items(:umbrella_lost).title
  end

test "changing a filter searches right away" do
    visit root_path
    assert_text items(:umbrella_lost).title
    select "鍵", from: "category"

    assert_text "自転車の鍵"
    assert_no_text items(:umbrella_lost).title
  end

  test "marking an item as resolved" do
    visit new_item_path(kind: "lost")
    fill_in "品名", with: "緑の筆箱"
    select "文房具", from: "種類"
    fill_in "場所", with: "教室 2-1"
    click_button "登録する"
    accept_confirm { click_button "解決済みにする" }

    assert_text "解決済みにしました"
    assert_no_button "解決済みにする"
  end
end

class AdminSystemTest < ApplicationSystemTestCase
  test "admin logs in and sees all items" do
    visit root_path
    click_link "管理者ログイン"
    fill_in "管理者パスワード", with: "test-admin-pass"
    click_button "ログイン"

    assert_text "管理者としてログインしました"
    assert_text items(:old_wallet).title
    click_link items(:umbrella_lost).title
    assert_link "編集"
  end
end
