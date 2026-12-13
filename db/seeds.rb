# サンプルデータ（何度実行しても重複しません）
today = Date.current
[
  { kind: "lost",  title: "青い折りたたみ傘", category: "傘", place: "図書館 2階", occurred_on: today - 2, description: "持ち手に白いテープを巻いています" },
  { kind: "found", title: "青い傘", category: "傘", place: "図書館", storage_place: "図書館カウンター", occurred_on: today - 1, description: "折りたたみ式。入口の傘立てにありました" },
  { kind: "found", title: "黒い長傘", category: "傘", place: "体育館", storage_place: "学生課", occurred_on: today - 3, description: "" },
  { kind: "lost",  title: "学生証の入ったパスケース", category: "財布・カード", place: "食堂", occurred_on: today - 1, description: "茶色の革。猫のキーホルダー付き" },
  { kind: "found", title: "茶色のパスケース", category: "財布・カード", place: "食堂の前", storage_place: "学生課", occurred_on: today, description: "猫のキーホルダーが付いています" },
  { kind: "found", title: "関数電卓", category: "文房具", place: "電気情報棟 3階", storage_place: "電気情報棟 事務室", occurred_on: today - 4, description: "名前シールははがれています" },
  { kind: "lost",  title: "自転車の鍵", category: "鍵", place: "駐輪場", occurred_on: today - 5, description: "赤いキーホルダー" },
  { kind: "lost",  title: "白いワイヤレスイヤホン", category: "スマホ・電子機器", place: "第1体育館", occurred_on: today - 2, description: "ケースごと" },

  # ---- ちょっとおもしろいサンプル（21件。「車」はチームのメンバー作）。「探しています」と「拾いました」のペアはマッチングのデモに使えます ----
  { kind: "found", title: "巨大なしまねっこのぬいぐるみ", category: "その他", place: "図書館 3階 閲覧席", storage_place: "図書館カウンター", occurred_on: today - 1, description: "高さ50cmくらい。座席をひとつ占領して静かに勉強していました" },
  { kind: "lost",  title: "しまねっこのぬいぐるみ（大）", category: "その他", place: "図書館", occurred_on: today - 2, description: "テスト勉強のお供です。名前はタマ。帽子が少し傾いています" },
  { kind: "found", title: "はんだごて（まだほんのり温かい）", category: "その他", place: "電気情報棟 実験室", storage_place: "電気情報棟 事務室", occurred_on: today, description: "電源は抜いておきました。こて台ごと置いてありました" },
  { kind: "lost",  title: "関数電卓（名前シール「ぼくの相棒」）", category: "文房具", place: "電気情報棟 3階 第2講義室", occurred_on: today - 4, description: "相棒がいないと微分ができません" },
  { kind: "found", title: "片方だけの上履き（27cm）", category: "衣類・帽子", place: "体育館前の廊下", storage_place: "学生課", occurred_on: today - 3, description: "右足だけ。もう片方の行方も気になります" },
  { kind: "lost",  title: "上履き 片方（右足）", category: "衣類・帽子", place: "体育館", occurred_on: today - 3, description: "左足だけで帰りました。27cm、かかとに名前" },
  { kind: "found", title: "レポートの束（締め切りは今日17時）", category: "教科書・ノート", place: "専攻科棟 プリンターの横", storage_place: "学生課", occurred_on: today, description: "表紙に大きく「絶対に落とすな」と書いてあります" },
  { kind: "found", title: "宍道湖のしじみ 1袋", category: "その他", place: "正門前のバス停", storage_place: "学生課の冷蔵庫", occurred_on: today, description: "生ものです。おみそ汁になる前に取りに来てください" },
  { kind: "lost",  title: "配線だらけのブレッドボードと Arduino", category: "スマホ・電子機器", place: "図書館 グループ学習室", occurred_on: today - 1, description: "電源を入れると LED が3回点滅します。ロボコンの心臓部です" },
  { kind: "found", title: "ブレッドボード（配線つき）", category: "スマホ・電子機器", place: "図書館 2階", storage_place: "図書館カウンター", occurred_on: today - 1, description: "電池をつなぐと LED がチカチカします" },
  { kind: "found", title: "ビニール傘 12本", category: "傘", place: "本館 玄関の傘立て", storage_place: "学生課", occurred_on: today - 6, description: "全部同じ透明のビニール傘。3か月以上置いたままです" },
  { kind: "lost",  title: "ビニール傘（特徴なし）", category: "傘", place: "本館 玄関", occurred_on: today - 5, description: "透明で、取っ手は白。どれも同じに見えます…" },
  { kind: "found", title: "弁当箱（中身入り・おにぎり3個）", category: "水筒・弁当箱", place: "食堂 窓ぎわの席", storage_place: "食堂のカウンター", occurred_on: today, description: "お昼前に見つけました。持ち主がお腹を空かせていないか心配です" },
  { kind: "lost",  title: "母の手作り弁当", category: "水筒・弁当箱", place: "食堂", occurred_on: today, description: "梅干しのおにぎり3個。今日の昼ごはん全部です" },
  { kind: "found", title: "寮の部屋の鍵（松江城のキーホルダー）", category: "鍵", place: "寮の前の自動販売機", storage_place: "寮務室", occurred_on: today - 1, description: "お釣りの取り出し口に入っていました" },
  { kind: "lost",  title: "寮の鍵", category: "鍵", place: "寮の前", occurred_on: today - 1, description: "松江城のキーホルダー付き。部屋に入れず友達の部屋にいます" },
  { kind: "found", title: "ロボコン用のタイヤ 1個", category: "その他", place: "グラウンドの隅", storage_place: "ものづくり工房", occurred_on: today - 4, description: "直径10cm。ものすごくグリップします" },
  { kind: "lost",  title: "線引きだらけの数学の教科書", category: "教科書・ノート", place: "第1講義室", occurred_on: today - 2, description: "大事な所に全部線を引いたら、全ページ黄色になりました" },
  { kind: "lost",  title: "白衣（ポケットにチョーク）", category: "衣類・帽子", place: "化学実験室", occurred_on: today - 3, description: "ポケットにチョーク2本と「明日は小テスト」のメモ" },
  { kind: "lost",  title: "車", category: "その他", place: "高専の坂道", occurred_on: today, description: "高専の坂道に違法駐車していたら撤去されていました" },
  { kind: "lost",  title: "USBメモリ（卒研データ全部入り）", category: "スマホ・電子機器", place: "情報処理センター", occurred_on: today - 1, description: "バックアップはありません。最優先でお願いします" }
].each do |attrs|
  Item.find_or_initialize_by(kind: attrs[:kind], title: attrs[:title]).update!(attrs)
end
puts "Items: #{Item.count}"

# 管理者（まだいないときだけ作る）。公開リポジトリなので、パスワードはコードに書かず環境変数で渡す。
#   例：read -rs ADMIN_INITIAL_PASSWORD && ADMIN_INITIAL_PASSWORD=$ADMIN_INITIAL_PASSWORD bin/rails db:seed
if Admin.none?
  if ENV["ADMIN_INITIAL_PASSWORD"].present?
    Admin.create!(password: ENV["ADMIN_INITIAL_PASSWORD"])
    puts "管理者を作成しました"
  else
    puts "管理者はまだありません（ADMIN_INITIAL_PASSWORD を指定して bin/rails db:seed を実行してください）"
  end
end
