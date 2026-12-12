module ItemsHelper
  def item_badges(item)
    safe_join([
      tag.span(item.kind_label, class: "badge #{item.lost? ? 'bg-warning text-dark' : 'bg-success'}"),
      tag.span(item.category, class: "badge bg-secondary"),
      (tag.span("解決済み", class: "badge bg-dark") if item.resolved?)
    ].compact, " ")
  end
end
