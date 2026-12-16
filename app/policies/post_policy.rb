class PostPolicy < BaseAvoPolicy
  def download_cover_photo? = true
  def download_audio? = true
  def download_trix_attachments? = true

  def view_comments? = true
end
