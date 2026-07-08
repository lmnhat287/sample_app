require "test_helper"

class MicropostsInterfaceTest < ActionDispatch::IntegrationTest
  def setup
    Rails.application.load_seed
    @tester = User.find_by(email: "nhat123@example.com")
    @other_user = User.last
    gif_binary = "GIF89a\x01\x00\x01\x00\x80\x00\x00\xff\xff\xff\x00\x00\x00!\xf9\x04\x01\x00\x00\x00\x00,\x00\x00\x00\x00\x01\x00\x01\x00\x00\x02\x02D\x01\x00;"
    @temp_file = Tempfile.new([ "virtual_image", ".gif" ])
    @temp_file.binmode
    @temp_file.write(gif_binary)
    @temp_file.rewind
    @uploaded_image = Rack::Test::UploadedFile.new(@temp_file.path, "image/gif")
  end
  def teardown
    if @temp_file
      @temp_file.close
      @temp_file.unlink # clear file after test
    end
  end
  test "micropost interface" do
    log_in_as(@tester)
    get root_path
    assert_select "div.pagination"
    assert_select "input[type=file]"
    # Invalid submission
    assert_no_difference "Micropost.count" do
      post microposts_path, params: { micropost: { content: "" } }
    end
    assert_select "div#error_explanation"
    assert_select "a[href=?]", "/?page=2" # Correct pagination link
    # Valid submission
    content = "This micropost really ties the room together"
    image = @uploaded_image
    assert_difference "Micropost.count", 1 do
      post microposts_path, params: { micropost: { content: content, image: image } }
    end
    assert @tester.microposts.first.image.attached?
    follow_redirect!
    assert_match content, response.body
    # Delete post
    assert_select "a", text: "delete"
    first_micropost = @tester.microposts.paginate(page: 1).first
    assert_difference "Micropost.count", -1 do
      delete micropost_path(first_micropost)
    end
    # Visit different user (no delete links)
    get user_path(@other_user)
    assert_select "a", text: "delete", count: 0
  end
  test "micropost sidebar count" do
    log_in_as(@tester)
    get root_path
    assert_match "#{@tester.microposts.count}", response.body
    # User with zero microposts
    other_user = @other_user
    log_in_as(other_user)
    get root_path
    assert_match "0 microposts", response.body
    other_user.microposts.create!(content: "A micropost")
    get root_path
    assert_match "1 micropost", response.body
  end
end
