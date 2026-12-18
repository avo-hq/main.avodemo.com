require "test_helper"

# explicit_authorization refuses a connection's tool pages unless the demo has a policy for them.
class AiConnectorToolsTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "a connection's owner can switch one of its tools off, and a colleague cannot" do
    owner = admin("owner")
    colleague = admin("colleague")
    tool = Avo::Ai::Connector.create!(user: owner, server_url: "https://mcp.example.com", audience: "everyone")
      .connector_tools.create!(name: "search_docs", digest: "x")
    path = "/avo/resources/avo_ai/connector_tools/#{tool.to_param}"

    sign_in owner
    get "#{path}/edit"
    assert_response :success
    patch path, params: {"avo/ai/connector_tool" => {policy: "off"}}
    assert_equal "off", tool.reload.policy

    sign_in colleague
    patch path, params: {"avo/ai/connector_tool" => {policy: "on"}}
    assert_response :forbidden
    # The MCP server asks the policy directly, without avo-ai's controller.
    refute Avo::Authorization::AuthorizationService.authorize_action(colleague, tool, :update,
      policy_class: Avo::Ai::ConnectorToolPolicy, raise_exception: false)
  end

  private

  def admin(name)
    User.create!(first_name: name, last_name: "Admin", email: "#{name}-#{SecureRandom.hex(4)}@example.com",
      password: "secreto123", roles: {"admin" => true})
  end
end
