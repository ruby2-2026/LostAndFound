class ApplicationController < ActionController::Base
  OWNED_COOKIE = :owned_item_ids
  GUEST_CONVERSATIONS_COOKIE = :guest_conversation_ids
  OWNED_LIMIT = 100
  GUEST_CONVERSATIONS_LIMIT = 100

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  helper_method :admin?, :owner?, :poster_browser?, :my_conversation_for

  private

    def current_admin
      return @current_admin if defined?(@current_admin)

      @current_admin = session[:admin_id] && Admin.find_by(id: session[:admin_id])
    end

    def admin?
      current_admin.present?
    end

    def owner?(item)
      admin? || owned_item_ids.include?(item.id)
    end

    def poster_browser?(item)
      owned_item_ids.include?(item.id)
    end

    def require_admin
      redirect_to admin_login_path, alert: "管理者としてログインしてください。" unless admin?
    end

    def owned_item_ids
      Array(cookies.signed[OWNED_COOKIE])
    end

    def guest_conversation_ids
      Array(cookies.signed[GUEST_CONVERSATIONS_COOKIE])
    end

    def remember_guest_conversation(conversation)
      cookies.permanent.signed[GUEST_CONVERSATIONS_COOKIE] = {
        value: (guest_conversation_ids + [ conversation.id ]).uniq.last(GUEST_CONVERSATIONS_LIMIT),
        httponly: true,
        same_site: :lax
      }
    end

    # 会話に参加している（投稿した人・連絡した人）ブラウザーの会話
    def participant_conversations
      Conversation.where(item_id: owned_item_ids).or(Conversation.where(id: guest_conversation_ids))
    end

    # このブラウザーで、この投稿について前に始めた会話（なければ nil）
    def my_conversation_for(item)
      item.conversations.where(id: guest_conversation_ids).order(:id).last
    end

    # このブラウザーあての通知（投稿した物について・始めた会話について）
    def my_notifications
      Notification.for_browser(owned_item_ids: owned_item_ids, conversation_ids: guest_conversation_ids)
    end

    # 見られる会話。管理者は荒らしなどを確かめられるよう、すべての会話を見られる
    def accessible_conversations
      admin? ? Conversation.all : participant_conversations
    end
end
