class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  helper_method :admin?

  private

    def current_admin
      return @current_admin if defined?(@current_admin)

      @current_admin = session[:admin_id] && Admin.find_by(id: session[:admin_id])
    end

    def admin?
      current_admin.present?
    end

    def require_admin
      redirect_to admin_login_path, alert: "管理者としてログインしてください。" unless admin?
    end
end
