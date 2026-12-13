require "test_helper"

class ItemMapTest < ActiveSupport::TestCase
  def item(**attrs)
    Item.new(kind: "lost", title: "青い傘", category: "傘", place: "図書館", occurred_on: Date.current, **attrs)
  end

  test "an item without a pin is fine" do
    assert item.valid?
    assert_not item.pinned?
  end

  test "a pin inside the map is saved" do
    assert item(map_x: 12.5, map_y: 99.99).valid?
    assert item(map_x: 12.5, map_y: 99.99).pinned?
  end

  test "a pin outside the map is not allowed" do
    assert_not item(map_x: -1, map_y: 50).valid?
    assert_not item(map_x: 50, map_y: 100.5).valid?
  end

  test "only one of the two positions is not allowed" do
    assert_not item(map_x: 30).valid?
  end
end
