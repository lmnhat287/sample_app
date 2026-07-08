require "test_helper"

class RelationshipTest < ActiveSupport::TestCase
  def setup
    @follower = User.create!(name: "Follower User", email: "follower@example.com",
                             password: "password", password_confirmation: "password")
    @followed = User.create!(name: "Followed User", email: "followed@example.com",
                             password: "password", password_confirmation: "password")
    @relationship = Relationship.new(follower_id: @follower.id,
                                     followed_id: @followed.id)
  end

  test "should be valid" do
    assert @relationship.valid?
  end

  test "should require a follower_id" do
    @relationship.follower_id = nil
    assert_not @relationship.valid?
  end

  test "should require a followed_id" do
    @relationship.followed_id = nil
    assert_not @relationship.valid?
  end
end
