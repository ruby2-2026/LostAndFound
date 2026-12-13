require "test_helper"

class ItemTest < ActiveSupport::TestCase
  def valid_item(attrs = {})
    Item.new({ kind: "lost", title: "青い傘", category: "傘", place: "図書館", occurred_on: Date.current }.merge(attrs))
  end

  test "valid with required fields" do
    assert valid_item.valid?
  end

  test "requires title, place and date" do
    assert_not valid_item(title: "").valid?
    assert_not valid_item(place: "").valid?
    assert_not valid_item(occurred_on: nil).valid?
  end

  test "database also refuses an item without required columns" do
    assert_raises(ActiveRecord::NotNullViolation) do
      Item.new(kind: "lost", title: nil, category: "傘", place: "図書館", occurred_on: Date.current).save!(validate: false)
    end
  end

  test "kind and category must be from the lists" do
    assert_not valid_item(kind: "stolen").valid?
    assert_not valid_item(category: "宇宙船").valid?
  end

  test "photo must be an image" do
    item = valid_item
    item.photo.attach(io: file_fixture("note.txt").open, filename: "note.txt", content_type: "text/plain")
    assert_not item.valid?
    item.photo.attach(io: file_fixture("photo.png").open, filename: "photo.png", content_type: "image/png")
    assert item.valid?
  end

  test "search hides resolved items unless asked" do
    assert_not_includes Item.search({}), items(:old_wallet)
    assert_includes Item.search({ show_resolved: "1" }), items(:old_wallet)
  end

  test "search by keyword, kind and category" do
    assert_equal [ items(:key_found) ], Item.search({ q: "自転車" }).to_a
    assert Item.search({ kind: "found" }).all? { |i| i.kind == "found" }
    assert Item.search({ category: "傘" }).all? { |i| i.category == "傘" }
  end

  test "search with several words and different kana or width" do
    assert_equal [ items(:key_found) ], Item.search({ q: "自転車　鍵" }).to_a
    assert_empty Item.search({ q: "自転車 傘" })

    phone = Item.create!(kind: "found", storage_place: "学生課", title: "スマホケース", category: "スマホ・電子機器", place: "食堂", occurred_on: Date.current)
    assert_includes Item.search({ q: "すまほ" }), phone
    assert_includes Item.search({ q: "ｽﾏﾎ" }), phone
  end

  test "search keeps percent sign as a normal letter" do
    assert_empty Item.search({ q: "%" })
  end

  test "matches finds found items of the same category near the date" do
    matches = items(:umbrella_lost).matches
    assert_includes matches, items(:umbrella_found)
    assert_not_includes matches, items(:key_found)
    assert matches.all? { |m| m.kind == "found" && m.category == "傘" }
  end

  test "matches are ranked by similarity" do
    far = Item.create!(kind: "found", storage_place: "学生課", title: "黒い長傘", category: "傘", place: "体育館", occurred_on: Date.current - 1)
    lost = items(:umbrella_lost)
    assert_equal items(:umbrella_found), lost.matches.first
    assert_operator lost.match_percent(items(:umbrella_found)), :>, lost.match_percent(far)
  end

  test "matching ignores width, case, kana and spaces" do
    lost = Item.create!(kind: "lost", title: "ｉＰｈｏｎｅのけーす", category: "スマホ・電子機器", place: "図書館2階", occurred_on: Date.current)
    found = Item.create!(kind: "found", storage_place: "学生課", title: "iPhoneのケース", category: "スマホ・電子機器", place: "図書館 2階", occurred_on: Date.current)
    assert_operator lost.match_percent(found), :>=, 80
  end

  test "one-letter titles can still match" do
    lost = Item.create!(kind: "lost", title: "鍵", category: "鍵", place: "駐輪場", occurred_on: Date.current)
    found = Item.create!(kind: "found", storage_place: "学生課", title: "鍵", category: "鍵", place: "正門", occurred_on: Date.current)
    assert_operator lost.match_percent(found), :>=, 60
  end

  test "date cannot be in the future" do
    assert_not valid_item(occurred_on: Date.current + 1).valid?
    assert valid_item(occurred_on: Date.current).valid?
  end

  test "too old items and resolved items are not matched" do
    old = Item.create!(kind: "found", storage_place: "学生課", title: "青い傘", category: "傘", place: "図書館", occurred_on: Date.current - 40)
    assert_not_includes items(:umbrella_lost).matches, old
    items(:umbrella_found).update!(resolved: true)
    assert_not_includes items(:umbrella_lost).matches, items(:umbrella_found)
    assert_empty items(:old_wallet).matches
  end

  test "found items need a storage place" do
    assert_not valid_item(kind: "found").valid?
    assert valid_item(kind: "found", storage_place: "学生課").valid?
    assert valid_item(kind: "lost").valid?
    assert_not valid_item(kind: "found", storage_place: "あ" * 51).valid?
  end

  test "sorted by report order" do
    first = Item.create!(kind: "lost", title: "最初の届け出", category: "傘", place: "図書館", occurred_on: Date.current, created_at: 2.days.ago)
    last = Item.create!(kind: "lost", title: "最後の届け出", category: "傘", place: "図書館", occurred_on: Date.current - 5, created_at: 1.minute.from_now)
    both = Item.where(id: [ first.id, last.id ])
    assert_equal [ last, first ], both.sorted("newest").to_a
    assert_equal [ first, last ], both.sorted("oldest").to_a
    assert_equal [ first, last ], both.sorted(nil).to_a
  end
end
