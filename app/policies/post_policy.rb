class PostPolicy < BaseAvoPolicy
  # The Media Library lists a file only when its record's policy allows show? and download_<attachment>?.
  def download_cover_photo? = true
  def download_audio? = true
  def download_trix_attachments? = true
end
