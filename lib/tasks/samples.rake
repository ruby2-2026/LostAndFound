# サンプルとして一度入れた「おもしろい落とし物・拾得物」20件を、すでに入っているデータベースから消すタスク
#   使い方：bin/rails samples:remove_funny
# 品名と区分がサンプルと完全に同じ投稿だけを消します（「車」や、ほかの人の投稿は消しません）。
namespace :samples do
  desc "おもしろいサンプル20件をデータベースから消す"
  task remove_funny: :environment do
    funny = [
      [ "found", "巨大なしまねっこのぬいぐるみ" ],
      [ "lost", "しまねっこのぬいぐるみ（大）" ],
      [ "found", "はんだごて（まだほんのり温かい）" ],
      [ "lost", "関数電卓（名前シール「ぼくの相棒」）" ],
      [ "found", "片方だけの上履き（27cm）" ],
      [ "lost", "上履き 片方（右足）" ],
      [ "found", "レポートの束（締め切りは今日17時）" ],
      [ "found", "宍道湖のしじみ 1袋" ],
      [ "lost", "配線だらけのブレッドボードと Arduino" ],
      [ "found", "ブレッドボード（配線つき）" ],
      [ "found", "ビニール傘 12本" ],
      [ "lost", "ビニール傘（特徴なし）" ],
      [ "found", "弁当箱（中身入り・おにぎり3個）" ],
      [ "lost", "母の手作り弁当" ],
      [ "found", "寮の部屋の鍵（松江城のキーホルダー）" ],
      [ "lost", "寮の鍵" ],
      [ "found", "ロボコン用のタイヤ 1個" ],
      [ "lost", "線引きだらけの数学の教科書" ],
      [ "lost", "白衣（ポケットにチョーク）" ],
      [ "lost", "USBメモリ（卒研データ全部入り）" ]
    ]
    count = 0
    funny.each do |kind, title|
      Item.where(kind: kind, title: title).find_each do |item|
        item.destroy!
        count += 1
      end
    end
    puts "おもしろいサンプルを #{count} 件消しました（残り #{Item.count} 件）"
  end
end
