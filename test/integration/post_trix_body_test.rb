require "test_helper"

# The Trix field docs (3.0 and 4.0) send readers to this form as the live Trix demo, so the
# editor has to render there and save through Action Text.
class PostTrixBodyTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  ORIGIN = "https://main.avodemo.com".freeze

  setup do
    sign_in User.create!(
      first_name: "Demo",
      last_name: "Admin",
      email: "trix-body-#{SecureRandom.hex(4)}@example.com",
      password: "secreto123",
      roles: {"admin" => true}
    )
  end

  test "the new post form renders a Trix editor for the trix body" do
    get "#{ORIGIN}/avo/resources/posts/new"

    assert_response :success
    assert_select "textarea#trix_post_trix_body[name='post[trix_body]']"
    assert_select "trix-editor[input='trix_post_trix_body']"
  end

  test "saving the trix body stores it as Action Text" do
    post_record = Post.create!(name: "Rich text")

    patch "#{ORIGIN}/avo/resources/posts/#{post_record.id}",
      params: {post: {trix_body: "<div>Hello from <strong>Trix</strong></div>"}}

    assert_response :redirect
    assert_kind_of ActionText::RichText, post_record.reload.trix_body
    assert_equal "Hello from Trix", post_record.trix_body.to_plain_text
  end
end
