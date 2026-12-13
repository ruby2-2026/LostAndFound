require "test_helper"

class ItemsHelperTest < ActionView::TestCase
  setup do
    @item = items(:umbrella_lost)
    @item.photo.attach(io: file_fixture("photo.png").open, filename: "photo.png", content_type: "image/png")
  end

  test "uses a resized photo when resizing is available" do
    assert_kind_of ActiveStorage::VariantWithRecord, photo_for(@item, :card)
  end

  test "shows the original photo when resizing is not available" do
    original = ActiveStorage.variant_transformer
    ActiveStorage.variant_transformer = nil
    assert_equal @item.photo, photo_for(@item, :card)
  ensure
    ActiveStorage.variant_transformer = original
  end
end
