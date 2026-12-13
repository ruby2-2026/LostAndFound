module ItemsHelper
  # 一覧ではスマホで撮った大きな写真をそのまま読み込まないよう、縮小した画像を使う
  PHOTO_SIZES = { card: { resize_to_fill: [ 600, 360 ] }, large: { resize_to_limit: [ 1200, 1200 ] } }.freeze

  # 縮小する道具（libvips）がない環境では、エラーにせず元の写真をそのまま出す
  def photo_for(item, size)
    return item.photo unless item.photo.variable? && ActiveStorage.variant_transformer

    item.photo.variant(PHOTO_SIZES.fetch(size))
  end

  def item_badges(item)
    safe_join([
      tag.span(item.kind_label, class: "kind-label kind-#{item.kind}"),
      tag.span(item.category, class: "category-label"),
      (tag.span("解決済み", class: "resolved-label") if item.resolved?)
    ].compact, " ")
  end
end
