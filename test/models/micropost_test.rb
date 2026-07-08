require "test_helper"

class MicropostTest < ActiveSupport::TestCase
  def setup
    Rails.application.load_seed
    @user = User.find_by(email: "test123@example.com")
    @micropost = @user.microposts.build(content: "Lorem ipsum")
  end

  test "should be valid" do
    assert @micropost.valid?
  end

  test "user id should be present" do
    @micropost.user_id = nil
    assert_not @micropost.valid?
  end

  test "content should be present" do
    @micropost.content = " "
    assert_not @micropost.valid?
  end

  test "content should be at most 140 characters" do
    @micropost.content = "a" * 141
    assert_not @micropost.valid?
  end

  test "order should be most recent first" do
    most_recent_post_in_db = Micropost.unscoped.order(created_at: :desc).first
    assert_equal most_recent_post_in_db, Micropost.first
  end
end
