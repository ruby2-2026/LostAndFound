module ApplicationHelper
  # ナビゲーションのリンク。今いるページは強調し、読み上げソフトにも伝える
  def nav_link(name, path, active: false)
    link_to name, path, class: [ "nav-link", ("active" if active) ], "aria-current": ("page" if active)
  end

  # 通知を押したときに開くページ
  def notification_target_path(notification)
    case notification.kind
    when "message" then conversation_path(notification.conversation_id)
    when "match" then item_path(notification.related_item_id)
    else item_path(notification.item_id)
    end
  end
end
