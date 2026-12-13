require "test_helper"

class ItemMapFlowTest < ActionDispatch::IntegrationTest
  test "the form shows the map" do
    get new_item_url
    assert_select "[data-controller=map-pin] img.campus-map-image"
  end

  test "a pin chosen on the map is saved and shown" do
    post items_url, params: { item: { kind: "lost", title: "青い傘", category: "傘", place: "図書館",
                                      occurred_on: Date.current, map_x: "25.5", map_y: "60" } }
    item = Item.last
    assert_in_delta 25.5, item.map_x.to_f
    assert_in_delta 60.0, item.map_y.to_f
    follow_redirect!
    assert_select "#item-map .campus-map-pin"
  end

  test "no map is shown when there is no pin" do
    post items_url, params: { item: { kind: "lost", title: "青い傘", category: "傘", place: "図書館",
                                      occurred_on: Date.current, map_x: "", map_y: "" } }
    follow_redirect!
    assert_select "#item-map", count: 0
  end
end
