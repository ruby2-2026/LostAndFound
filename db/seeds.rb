# サンプルデータ（何度実行しても重複しません）
today = Date.current
[
  { kind: "lost",  title: "青い折りたたみ傘", category: "傘", place: "図書館 2階", occurred_on: today - 2, description: "持ち手に白いテープを巻いています" },
  { kind: "found", title: "青い傘", category: "傘", place: "図書館", occurred_on: today - 1, description: "折りたたみ式。入口の傘立てにありました" },
  { kind: "found", title: "黒い長傘", category: "傘", place: "体育館", occurred_on: today - 3, description: "" },
  { kind: "lost",  title: "学生証の入ったパスケース", category: "財布・カード", place: "食堂", occurred_on: today - 1, description: "茶色の革。猫のキーホルダー付き" },
  { kind: "found", title: "茶色のパスケース", category: "財布・カード", place: "食堂の前", occurred_on: today, description: "猫のキーホルダーが付いています" },
  { kind: "found", title: "関数電卓", category: "文房具", place: "電気情報棟 3階", occurred_on: today - 4, description: "名前シールははがれています" },
  { kind: "lost",  title: "自転車の鍵", category: "鍵", place: "駐輪場", occurred_on: today - 5, description: "赤いキーホルダー" },
  { kind: "lost",  title: "白いワイヤレスイヤホン", category: "スマホ・電子機器", place: "第1体育館", occurred_on: today - 2, description: "ケースごと" }
].each do |attrs|
  Item.find_or_create_by!(kind: attrs[:kind], title: attrs[:title]) { |item| item.assign_attributes(attrs) }
end
puts "Items: #{Item.count}"
