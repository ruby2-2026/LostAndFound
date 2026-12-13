require "test_helper"

class AdminTest < ActiveSupport::TestCase
  test "authenticates with the right password only" do
    assert admins(:admin).authenticate("test-admin-pass")
    assert_not admins(:admin).authenticate("wrong")
  end

  test "password must be at least 5 characters" do
    assert_not Admin.new(password: "1234").valid?
    assert Admin.new(password: "12345").valid?
  end
end
