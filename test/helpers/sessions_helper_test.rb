require "test_helper"

class SessionsHelperTest < ActionView::TestCase
  def setup
    Rails.application.load_seed
    @user = User.find_by(email: "nhat123@example.com")
    remember(@user)
  end

  test "current_user returns right user when session is nil" do
    assert_equal @user, current_user
    assert is_logged_in?
  end

  test "current_user returns nil when remember digest is wrong" do
    @user.update_attribute(:remember_digest, User.digest(User.new_token))
    assert_nil current_user
  end
end
