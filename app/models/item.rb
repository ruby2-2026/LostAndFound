class Item < ApplicationRecord
  KINDS = { "lost" => "探しています", "found" => "拾いました" }.freeze
  CATEGORIES = %w[財布・カード 鍵 スマホ・電子機器 文房具 衣類・帽子 傘 水筒・弁当箱 教科書・ノート その他].freeze
  PHOTO_TYPES = %w[image/jpeg image/png image/gif image/webp].freeze
  # ピンを立てる地図の画像（app/assets/images の中）
  CAMPUS_MAP_IMAGE = "campus_map.svg"

  has_one_attached :photo
  has_many :notifications, dependent: :delete_all
  has_many :related_notifications, class_name: "Notification", foreign_key: :related_item_id, dependent: :delete_all
  has_many :conversations, dependent: :destroy

  # この点数以上で似ていれば「候補になりそうな投稿が登録されました」と知らせる
  MATCH_NOTIFY_PERCENT = 20

  after_create_commit :notify_possible_matches
  after_update_commit :notify_resolved, if: -> { saved_change_to_resolved?(from: false, to: true) }

  validates :kind, inclusion: { in: KINDS.keys }
  validates :title, presence: true, length: { maximum: 50 }
  validates :category, inclusion: { in: CATEGORIES }
  validates :place, presence: true, length: { maximum: 50 }
  validates :storage_place, length: { maximum: 50 }
  validate :occurred_on_cannot_be_in_future
  validates :storage_place, presence: true, if: -> { kind == "found" }
  validates :occurred_on, presence: true
  validates :description, length: { maximum: 500 }
  validate :photo_must_be_image
  validates :map_x, :map_y, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }, allow_nil: true
  validate :map_pin_needs_both

  scope :unresolved, -> { where(resolved: false) }

  # 一覧の並び順（届け出順 = 登録した順）
  SORTS = { "date" => "日付の新しい順", "newest" => "届け出の新しい順", "oldest" => "届け出の古い順" }.freeze

  def self.sorted(key)
    case key
    when "newest" then order(created_at: :desc, id: :desc)
    when "oldest" then order(created_at: :asc, id: :asc)
    else order(occurred_on: :desc, created_at: :desc)
    end
  end

  def self.search(params)
    items = all
    items = items.unresolved unless params[:show_resolved] == "1"
    items = items.where(kind: params[:kind]) if KINDS.key?(params[:kind])
    items = items.where(category: params[:category]) if CATEGORIES.include?(params[:category])
    keywords(params[:q]).each do |word|
      items = items.where(keyword_condition(word))
    end
    items
  end

  SEARCH_COLUMNS = %i[title description place storage_place].freeze

  # スペース（全角も）で区切った言葉を、すべて含む投稿を探す（最大5語）
  def self.keywords(query)
    query.to_s.unicode_normalize(:nfkc).split(/\s+/).compact_blank.first(5)
  end

  # 「すまほ」でも「スマホ」でも見つかるよう、ひらがな・カタカナの両方で探す
  def self.keyword_condition(word)
    variants = [ word, word.tr("ぁ-ゖ", "ァ-ヶ"), word.tr("ァ-ヶ", "ぁ-ゖ") ].uniq
    variants.map do |variant|
      pattern = "%#{sanitize_sql_like(variant)}%"
      SEARCH_COLUMNS.map { |column| arel_table[column].matches(pattern, "\\") }.reduce(:or)
    end.reduce(:or)
  end

  def kind_label = KINDS[kind]
  def pinned? = map_x.present? && map_y.present?
  def lost? = kind == "lost"

  MATCH_DAYS = 14

  def opposite_kind = lost? ? "found" : "lost"

  # 反対側（探している ⇔ 拾った）の未解決の投稿のうち、種類が同じで日付が近いものを似ている順に返す
  def matches(limit: 6)
    return [] if resolved?

    Item.unresolved
        .where(kind: opposite_kind, category: category)
        .where(occurred_on: (occurred_on - MATCH_DAYS)..(occurred_on + MATCH_DAYS))
        .with_attached_photo.to_a
        .sort_by { |other| -match_percent(other) }
        .first(limit)
  end

  # 品名・特徴の文字の似ている度合い、場所の一致、日付の近さから点数を付ける（0〜100）
  # 並べ替えと画面表示で同じ相手を2回計算しないよう、結果を覚えておく
  def match_percent(other)
    (@match_percents ||= {})[other.id] ||= begin
      score = similarity(title, other.title) * 60 + similarity(description, other.description) * 20
      score += 20 if same_place?(other)
      score -= (other.occurred_on - occurred_on).abs.to_i
      score.round.clamp(0, 100)
    end
  end

  private

    # 新しい投稿が、反対側（探している ⇔ 拾った）の投稿の候補になりそうなら、その投稿者に知らせる
    def notify_possible_matches
      matches(limit: 50).each do |other|
        next if other.match_percent(self) < MATCH_NOTIFY_PERCENT

        Notification.create!(
          item: other, related_item: self, audience: "owner", kind: "match",
          message: lost? ? "「#{other.title}」を探している人の投稿「#{title}」が登録されました。持ち主かもしれません" :
                           "「#{other.title}」の候補になりそうな拾い物「#{title}」が登録されました"
        )
      end
    end

    # 解決済みになったら、この投稿についてチャットした人に知らせる
    def notify_resolved
      text = lost? ? "「#{title}」は見つかり、解決済みになりました" : "「#{title}」の持ち主が見つかり、解決済みになりました"
      conversations.find_each do |conversation|
        Notification.create!(item: self, conversation: conversation, audience: "visitor", kind: "resolved", message: text)
      end
    end

    def map_pin_needs_both
      errors.add(:base, "地図のピンの位置が正しくありません。もう一度地図をタップしてください。") if map_x.present? ^ map_y.present?
    end

    # まだ来ていない日になくしたり拾ったりはできないので、未来の日付ははじく
    def occurred_on_cannot_be_in_future
      errors.add(:occurred_on, "に未来の日付は入れられません") if occurred_on.present? && occurred_on > Date.current
    end

    def photo_must_be_image
      return unless photo.attached?

      errors.add(:photo, "は JPEG・PNG・GIF・WebP の画像にしてください") unless photo.content_type.in?(PHOTO_TYPES)
      errors.add(:photo, "は 5MB 以下にしてください") if photo.blob.byte_size > 5.megabytes
    end

    def similarity(a, b)
      x = bigrams(a)
      y = bigrams(b)
      return 0.0 if x.empty? || y.empty?

      (x & y).size.to_f / (x | y).size
    end

    # 「図書館」と「図書館 2階」のように、片方がもう片方を含んでいれば同じ場所とみなす
    def same_place?(other)
      a = normalize(place)
      b = normalize(other.place)
      a.present? && b.present? && (a.include?(b) || b.include?(a))
    end

    # 日本語でも使えるよう、隣り合う2文字ずつの組で比べる（1文字だけのときはその文字で比べる）
    def bigrams(text)
      chars = normalize(text).chars
      return chars.to_set if chars.size == 1

      chars.each_cons(2).map(&:join).to_set
    end

    # 全角・半角、大文字・小文字、ひらがな・カタカナ、空白の違いをそろえる
    def normalize(text)
      text.to_s.unicode_normalize(:nfkc).downcase.tr("ぁ-ゖ", "ァ-ヶ").gsub(/\s+/, "")
    end
end
