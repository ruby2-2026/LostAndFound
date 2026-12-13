class AddMapPinToItems < ActiveRecord::Migration[8.1]
  def change
    # 地図の画像の左上を (0, 0)、右下を (100, 100) としたときのピンの位置（%）
    add_column :items, :map_x, :decimal, precision: 5, scale: 2
    add_column :items, :map_y, :decimal, precision: 5, scale: 2
  end
end
