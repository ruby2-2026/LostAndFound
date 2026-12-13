# 管理者パスワードの変更（初期パスワードから変えられるように）
class AdminPasswordsController < ApplicationController
  before_action :require_admin

  def edit
  end

  def update
    attrs = params.expect(admin: [ :password, :password_confirmation ])
    if !current_admin.authenticate(params[:current_password].to_s)
      flash.now[:alert] = "今のパスワードが違います。"
    elsif attrs[:password].blank?
      flash.now[:alert] = "新しいパスワードを入力してください。"
    elsif current_admin.update(attrs)
      return redirect_to admin_items_path, notice: "パスワードを変更しました。"
    else
      flash.now[:alert] = current_admin.errors.full_messages.to_sentence
    end
    render :edit, status: :unprocessable_entity
  end
end
