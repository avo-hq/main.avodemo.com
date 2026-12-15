require "test_helper"

# Authors come live from OpenAlex. A rate-limit or error body has no "meta", which used to crash the index (500).
class AuthorsHttpResourceTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "an OpenAlex error body shows the API's message instead of crashing" do
    error_response = Struct.new(:parsed_response, :headers)
      .new({"error" => "Rate limit exceeded", "message" => "Too many requests"}, {})
    Avo::HttpResource::Client.define_singleton_method(:get) { |*| error_response }
    sign_in User.create!(
      first_name: "Demo",
      last_name: "Admin",
      email: "authors-#{SecureRandom.hex(4)}@example.com",
      password: "secreto123",
      roles: {"admin" => true}
    )

    get "https://main.avodemo.com/avo/resources/authors"

    assert_redirected_to "https://main.avodemo.com/avo/"
    assert_equal "The external API returned an error: Too many requests", flash[:error]
  ensure
    Avo::HttpResource::Client.singleton_class.remove_method :get
  end
end
