class NotificationsController < ApplicationController
  # 通知の一覧。開いたら既読にする
  def index
    @notifications = my_notifications.includes(:item).recent.limit(50).to_a
    my_notifications.mark_read!
  end

  # 画面上部の件数と、ブラウザーの通知に使う（数十秒ごとに読みに来る）
  def summary
    unread = my_notifications.unread.recent
    render json: {
      unread_count: unread.count,
      latest: unread.limit(5).map { |n| { id: n.id, message: n.message, url: helpers.notification_target_path(n) } }
    }
  end
end
