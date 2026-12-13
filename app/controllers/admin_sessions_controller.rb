# 管理者のログイン・ログアウト
class AdminSessionsController < ApplicationController
  rate_limit to: 10, within: 3.minutes, only: :create,
             with: -> { redirect_to admin_login_path, alert: "試した回数が多すぎます。しばらく待ってからやり直してください。" }

  def new
  end

  def create
    admin = Admin.first
    if admin&.authenticate(params[:password].to_s)
      reset_session
      session[:admin_id] = admin.id
      redirect_to admin_items_path, notice: "管理者としてログインしました。"
    else
      flash.now[:alert] = "パスワードが違います。"
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session
    redirect_to root_path, notice: "ログアウトしました。", status: :see_other
  end
end
