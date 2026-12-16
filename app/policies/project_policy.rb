class ProjectPolicy < BaseAvoPolicy
  def download_files? = true

  def view_users? = true
  def view_comments? = true
  def view_reviews? = true
end
