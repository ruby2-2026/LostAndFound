# 管理者（パスワードは bcrypt でハッシュ化して保存し、平文は残しません）
class Admin < ApplicationRecord
  has_secure_password
  validates :password, length: { minimum: 6 }, allow_nil: true
end
