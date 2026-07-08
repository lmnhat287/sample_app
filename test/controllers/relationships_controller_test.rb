require "test_helper"

class RelationshipsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user     = User.create!(name: "Test User 1", email: "test1@example.com",
                             password: "password", password_confirmation: "password")
    @other    = User.create!(name: "Test User 2", email: "test2@example.com",
                             password: "password", password_confirmation: "password")
    @relationship = @user.active_relationships.create!(followed_id: @other.id)
  end

  test "create should require logged-in user" do
    assert_no_difference "Relationship.count" do
      post relationships_path
    end
    assert_redirected_to login_url
  end

  test "destroy should require logged-in user" do
    assert_no_difference "Relationship.count" do
      delete relationship_path(@relationship)
    end
    assert_redirected_to login_url
  end
end
