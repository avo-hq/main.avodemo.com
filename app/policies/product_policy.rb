class ProductPolicy < BaseAvoPolicy
  # The Media Library lists a file only when its record's policy allows show? and download_<attachment>?.
  def download_image? = true
  def download_images? = true
end
