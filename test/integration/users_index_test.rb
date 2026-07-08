require "test_helper"

class UsersIndexTest < ActionDispatch::IntegrationTest
  def setup
    Rails.application.load_seed
    @admin = User.find_by(email: "nhat123@example.com")
    @non_admin = User.find_by(email: "test123@example.com")
    @unactivated_user = User.find_by(email: "test234@example.com")
  end
  test "index including pagination and delete links" do
    log_in_as(@admin)
    get users_path
    assert_template "users/index"
    assert_select "div.pagination", count: 2
    first_page_of_users = User.where(activated: true).paginate(page: 1, per_page: 15)
    first_page_of_users.each do |user|
      assert_select "a[href=?]", user_path(user), text: user.name
      unless user == @admin
        assert_select "a[href=?]", user_path(user), text: "delete"
      end
    end
    assert_difference "User.count", -1 do
      delete user_path (@non_admin)
    end
  end

  test "index as non-admin" do
    log_in_as (@non_admin)
    get users_path
    assert_select "a", text: "delete", count: 0
  end

  test "index as admin including pagination and delete links" do
    log_in_as(@admin)
    get users_path
    assert_template "users/index"
    assert_select "div.pagination"

    # get first page of activated user to cross-check
    first_page_of_users = User.where(activated: true).paginate(page: 1, per_page: 15)
    first_page_of_users.each do |user|
      assert_select "a[href=?]", user_path(user), text: user.name
      unless user == @admin
        assert_select "a[href=?]", user_path(user), text: "delete"
      end
    end
    unactivated_user = @unactivated_user
    assert_select "a[href=?]", user_path(unactivated_user), count: 0
  end

  test "should redirect show when user not activated" do
    get user_path(@unactivated_user)
    assert_redirected_to root_url
  end
end
