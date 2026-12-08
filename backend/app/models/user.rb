class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :jwt_authenticatable, jwt_revocation_strategy: JwtDenylist
  belongs_to :prefecture
  validates :name, presence: true
  validate :photo_size
  validate :photo_format
  
  has_one_attached :photo do |attachable|
    attachable.variant :profile, resize_to_limit: [400, 400]
  end
  
  private
  
  def photo_size
    return unless photo.attached?
    
    if photo.blob.byte_size > 20.megabytes
      errors.add(:photo, "は20MB以下にしてください")
    end
  end

  def photo_format
    return unless photo.attached?

    allowed_types = [Mime[:jpeg].to_s, Mime[:png].to_s, Mime[:webp].to_s]
    unless allowed_types.include?(photo.blob.content_type)
      errors.add(:photo, "はJPEG、PNG、WebPのいずれかにしてください")
    end
  end
end
