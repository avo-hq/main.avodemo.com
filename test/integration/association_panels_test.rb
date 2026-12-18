require "test_helper"

# explicit_authorization hides an association panel whose policy has no view_<association>? method.
class AssociationPanelsTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "show pages render their association panels" do
    user = User.create!(
      first_name: "Demo",
      last_name: "Admin",
      email: "panels-#{SecureRandom.hex(4)}@example.com",
      password: "secreto123",
      roles: {"admin" => true}
    )
    sign_in user
    # An empty has_one shows no panel, so the user gets a post and the team an admin.
    post = Post.create!(name: "Panels", user: user)
    team = Team.create!(name: "Panels")
    TeamMembership.create!(team: team, user: user, level: "admin")

    {
      "posts/#{post.to_param}" => %w[comments],
      "users/#{user.to_param}" => %w[teams people spouses projects post posts comments],
      "teams/#{team.to_param}" => %w[admin team_members reviews],
      "projects/#{Project.create!(name: "Panels", users_required: 10).to_param}" => %w[users comments reviews],
      "people/#{Person.create!(name: "Panels").to_param}" => %w[spouses],
      "fish/#{Fish.create!(name: "Panels").to_param}" => %w[reviews],
      "avo_ai/connectors/#{Avo::Ai::Connector.create!(user: user, server_url: "https://mcp.example.com").to_param}" => %w[connector_tools]
    }.each do |path, associations|
      get "/avo/resources/#{path}"
      frames = css_select("turbo-frame[id*='_field_show_']").to_h { [it["id"][/_field_show_(.+)\z/, 1], it["src"]] }

      associations.each do |association|
        assert frames.key?(association), "#{path} has no #{association} panel"
        get frames[association]
        assert_response :success, "#{path} #{association} panel"
      end
    end
  end

  # Team lists its users as team_members; a users field named an association Team does not have.
  test "a team's users URL answers 404, not 500" do
    sign_in User.create!(first_name: "Demo", last_name: "Admin", email: "panels-#{SecureRandom.hex(4)}@example.com",
      password: "secreto123", roles: {"admin" => true})

    get "/avo/resources/teams/#{Team.create!(name: "Panels").to_param}/users"

    assert_response :not_found
  end
end
