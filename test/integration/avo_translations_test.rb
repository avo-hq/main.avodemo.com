require "test_helper"

class AvoTranslationsTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "the index selection count follows the theme's text color" do
    sign_in User.create!(
      first_name: "Selection",
      last_name: "Admin",
      email: "selection-#{SecureRandom.hex(4)}@example.com",
      password: "secreto123",
      roles: {"admin" => true}
    )
    2.times { |index| Team.create!(name: "Selection #{index}") }

    get "/avo/resources/teams", params: {per_page: 1}

    assert_response :success
    assert_select "[data-item-select-all-target=unselectedMessage] span.font-bold", minimum: 2
    assert_select "[data-item-select-all-target=selectAllOverlay] span.text-gray-700", 0
  end
end
