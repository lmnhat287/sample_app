require "test_helper"

class MicropostsControllerTest < ActionDispatch::IntegrationTest
  def setup
    Rails.application.load_seed
    @tester = User.find_by(email: "test123@example.com")
    @micropost = @tester.microposts.first
    @other_user = User.first
  end
  test "should redirect create when not logged in" do
    assert_no_difference "Micropost.count" do
      post microposts_path, params: { micropost: { content: "Lorem ipsum" } }
    end
    assert_redirected_to login_url
  end
  test "should redirect destroy when not logged in" do
    assert_no_difference "Micropost.count" do
      delete micropost_path(@micropost)
    end
    assert_redirected_to login_url
  end
  test "should redirect destroy for wrong micropost" do
    log_in_as(@tester)
    wrong_micropost = @other_user.microposts.first
    assert_no_difference "Micropost.count" do
      delete micropost_path(wrong_micropost)
    end
    assert_redirected_to root_url
  end
end
