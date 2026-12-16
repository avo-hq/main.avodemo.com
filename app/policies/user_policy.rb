class UserPolicy < BaseAvoPolicy
  def download_cv? = true

  def view_teams? = true
  def view_people? = true
  def view_spouses? = true
  def view_projects? = true
  def view_post? = true
  def view_posts? = true
  def view_comments? = true
end
