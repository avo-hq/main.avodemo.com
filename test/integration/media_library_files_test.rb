require "test_helper"

# Since avo 4.5.4 the Media Library lists a file only when its record's policy allows show? and
# download_<attachment>?. A policy without the second one hides every file of that attachment.
class MediaLibraryFilesTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  # https on purpose, matching the other integration tests: plain http is refused outside localhost.
  ORIGIN = "https://main.avodemo.com".freeze

  test "lists a file attached to a record" do
    user = User.create!(
      first_name: "Demo",
      last_name: "Admin",
      email: "media-library-#{SecureRandom.hex(4)}@example.com",
      password: "secreto123",
      roles: {"admin" => true}
    )
    user.cv.attach(io: StringIO.new("cv"), filename: "cv.txt", content_type: "text/plain")
    sign_in user

    get "#{ORIGIN}/avo/media-library"

    assert_response :success
    assert_select "##{ActionView::RecordIdentifier.dom_id(user.cv.blob)}"
  end

  test "every attachment on a resource's model has a download rule" do
    missing = Avo::Resources::ResourceManager.build.valid_resources.flat_map do |resource|
      model = resource.model_class
      next [] unless model.respond_to?(:reflect_on_all_attachments)

      policy = resource.authorization_policy || Pundit::PolicyFinder.new(model).policy
      model.reflect_on_all_attachments.map { |attachment| "download_#{attachment.name}?" }
        .reject { |rule| policy&.method_defined?(rule) }
        .map { |rule| "#{policy || model}##{rule}" }
    end

    assert_empty missing.uniq
  end
end
