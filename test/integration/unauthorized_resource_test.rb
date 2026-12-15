require "test_helper"

# Avo::Resources::Unauthorized sits behind a deny-all policy, so Avo must refuse its pages, not error on them.
class UnauthorizedResourceTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "Avo refuses the deny-all resource's pages to an admin" do
    sign_in User.create!(
      first_name: "Demo",
      last_name: "Admin",
      email: "unauthorized-#{SecureRandom.hex(4)}@example.com",
      password: "secreto123",
      roles: {"admin" => true}
    )
    record = Unauthorized.create!(name: "Hidden")

    get "/avo/resources/unauthorizeds"
    assert_response :forbidden

    # The policy scope resolves to none, so the record is not found at all.
    get "/avo/resources/unauthorizeds/#{record.to_param}"
    assert_response :not_found
  end
end
