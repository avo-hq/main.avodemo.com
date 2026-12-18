require "test_helper"

# explicit_authorization refuses a connection's tool pages unless the demo has a policy for them.
class AiConnectorToolsTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "a connection's owner can switch one of its tools off, and a colleague cannot" do
    owner = admin("owner")
    tool = Avo::Ai::Connector.create!(user: owner, server_url: "https://mcp.example.com", audience: "everyone")
      .connector_tools.create!(name: "search_docs", digest: "x")
    path = "/avo/resources/avo_ai/connector_tools/#{tool.to_param}"

    sign_in admin("colleague")
    patch path, params: {"avo/ai/connector_tool" => {policy: "off"}}
    assert_response :forbidden

    sign_in owner
    get "#{path}/edit"
    assert_response :success
    patch path, params: {"avo/ai/connector_tool" => {policy: "off"}}
    assert_equal "off", tool.reload.policy
  end

  private

  def admin(name)
    User.create!(first_name: name, last_name: "Admin", email: "#{name}-#{SecureRandom.hex(4)}@example.com",
      password: "secreto123", roles: {"admin" => true})
  end
end
