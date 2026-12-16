require "test_helper"

# Column's drag-and-drop ordering only shows in the Board page's Columns panel.
class KanbanBoardColumnsTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "the Board page lists its columns with drag handles" do
    sign_in User.create!(
      first_name: "Demo",
      last_name: "Admin",
      email: "board-columns-#{SecureRandom.hex(4)}@example.com",
      password: "secreto123",
      roles: {"admin" => true}
    )
    board = Avo::Kanban::Board.create!(
      name: "Engineering",
      allowed_resources: ["Avo::Resources::Issue"],
      property: "status"
    )
    board.columns.create!(name: "In review", value: "review")

    get "/avo/resources/boards/#{board.to_param}/columns?turbo_frame=has_many_field_show_columns&view=show"

    assert_response :success
    assert_includes response.body, "In review"
    assert_select ".handle"
  end
end
