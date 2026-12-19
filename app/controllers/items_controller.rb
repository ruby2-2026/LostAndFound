class ItemsController < ApplicationController
  # 自分が投稿したもののIDを、改ざんできない（署名付きの）Cookie に覚えておく
  before_action :set_item, only: %i[ show edit update destroy resolve ]
  before_action :require_owner, only: %i[ edit update destroy resolve ]

  PER_PAGE = 12
  # 一覧の検索条件・並び順・ページ。ほかのページから戻っても同じ条件で見られるよう覚えておく
  FILTER_KEYS = %w[ q kind category sort show_resolved page mine ].freeze

  def index
    if params[:reset].present?
      session.delete(:item_filters)
      redirect_to items_path
      return
    end

    # 「一覧に戻る」などから来たときは、前の条件の一覧を開く
    if params[:back].present?
      redirect_to items_path(session[:item_filters].presence || {})
      return
    end
    session[:item_filters] = params.permit(*FILTER_KEYS).to_h.compact_blank

    # 「自分の投稿」では、このブラウザーで登録した物だけを（解決済みも含めて）出す
    @mine = params[:mine].present?
    items = Item.search(@mine ? params.permit(*FILTER_KEYS).merge(show_resolved: "1") : params)
    items = items.where(id: owned_item_ids) if @mine
    @total = items.count
    @last_page = [ (@total / PER_PAGE.to_f).ceil, 1 ].max
    @page = params[:page].to_i.clamp(1, @last_page)
    @items = items.with_attached_photo.sorted(params[:sort]).limit(PER_PAGE).offset((@page - 1) * PER_PAGE)
  end

  def show
    @matches = @item.matches
  end

  def new
    @item = Item.new(kind: params[:kind].presence_in(Item::KINDS.keys) || "lost", occurred_on: Date.current)
  end

  def edit
  end

  def create
    @item = Item.new(item_params)
    if @item.save
      remember_owner(@item)
      # 自分の別の投稿どうしが候補になっても、自分に「候補が登録されました」と知らせない
      Notification.where(kind: "match", related_item: @item, item_id: owned_item_ids).delete_all
      redirect_to @item, notice: "登録しました。下の「マッチング候補」も確認してください。"
    else
      render :new, status: 422
    end
  end

  def update
    if @item.update(item_params)
      redirect_to(back_to_admin? ? admin_items_path : @item, notice: "更新しました。")
    else
      render :edit, status: 422
    end
  end

  def destroy
    @item.destroy!
    redirect_to (back_to_admin? ? admin_items_path : items_path), notice: "削除しました。", status: :see_other
  end

  def resolve
    @item.update!(resolved: true)
    # 管理者ページから押したときは、管理者ページに戻る
    back_to = back_to_admin? ? admin_items_path : @item
    redirect_to back_to, notice: "「#{@item.title}」を解決済みにしました。"
  end

  private

    # 管理者ページから操作したときは、終わったら管理者ページに戻る（ホームや詳細に飛ばさない）
    def back_to_admin?
      params[:from] == "admin" && admin?
    end

    def set_item
      @item = Item.find(params.expect(:id))
    end

    def remember_owner(item)
      cookies.permanent.signed[OWNED_COOKIE] = {
        value: (owned_item_ids + [ item.id ]).last(OWNED_LIMIT), httponly: true, same_site: :lax
      }
    end

    # 編集・削除・解決は、投稿した人（同じブラウザ）だけができる
    def require_owner
      return if owner?(@item)

      redirect_to @item, alert: "この投稿を変更できるのは、投稿した人（投稿したときと同じブラウザ）だけです。"
    end

    def item_params
      params.expect(item: [ :kind, :title, :category, :place, :storage_place, :occurred_on, :description, :photo, :map_x, :map_y ])
    end
end
