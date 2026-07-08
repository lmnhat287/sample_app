require "test_helper"

class FollowingTest < ActionDispatch::IntegrationTest
  def setup
    Rails.application.load_seed
    @user = User.find_by(email: "nhat123@example.com")
    @other = User.find_by(email: "test123@example.com")
    log_in_as(@user)
  end

  test "following page" do
    get following_user_path(@user)
    assert_not @user.following.empty?
    assert_match @user.following.count.to_s, response.body
    @user.following.paginate(page: 1, per_page: 10).each do |user|
      assert_select "a[href=?]", user_path(user)
    end
  end

  test "followers page" do
    get followers_user_path(@user)
    assert_not @user.followers.empty?
    assert_match @user.followers.count.to_s, response.body
    @user.followers.paginate(page: 1, per_page: 10).each do |user|
      assert_select "a[href=?]", user_path(user)
    end
  end

  test "should follow a user the standard way" do
    assert_difference "@user.following.count", 1 do
      post relationships_path, params: { followed_id: @other.id }
    end
  end

  test "should follow a user with Turbo Stream" do
    assert_difference "@user.following.count", 1 do
      post relationships_path, as: :turbo_stream, params: { followed_id: @other.id }
    end
    assert_response :success
    assert_match "turbo-stream", response.body
  end

  test "should unfollow a user the standard way" do
    @user.follow(@other)
    relationship = @user.active_relationships.find_by(followed_id: @other.id)
    assert_difference "@user.following.count", -1 do
      delete relationship_path(relationship)
    end
  end

  test "should unfollow a user with Turbo Stream" do
    @user.follow(@other)
    relationship = @user.active_relationships.find_by(followed_id: @other.id)
    assert_difference "@user.following.count", -1 do
      delete relationship_path(relationship), as: :turbo_stream
    end
    assert_response :success
    assert_match "turbo-stream", response.body
  end

  test "feed on Home page" do
    log_in_as(@other)
    get root_path
    @user.feed.paginate(page: 1, per_page: 30).each do |micropost|
      assert_match CGI.escapeHTML(micropost.content), response.body
    end
  end
end
