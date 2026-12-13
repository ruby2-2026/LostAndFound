# 管理者だけが見られる、登録済みの物すべて（解決済みも含む）の一覧
class AdminItemsController < ApplicationController
  before_action :require_admin

  def index
    @items = Item.order(created_at: :desc)
  end
end
