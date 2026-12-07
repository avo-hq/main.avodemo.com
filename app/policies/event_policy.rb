class EventPolicy < BaseAvoPolicy
  # The Media Library lists a file only when its record's policy allows show? and download_<attachment>?.
  def download_profile_photo? = true
  def download_cover_photo? = true
end
