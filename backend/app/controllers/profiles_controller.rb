class ProfilesController < ApplicationController
  wrap_parameters false
  PROFILE_FIELDS = %i[name prefecture_id photo].freeze

  before_action :authenticate_user!, only: [:show, :update, :photo]
  before_action only: :update do
    validate_user_input(*PROFILE_FIELDS)
  end

  def show
    user = current_user
    user_data = user.slice(:id, :name, :prefecture_id)
    
    user_data[:photo_url] = user.photo.attached? ? profile_photo_url : nil
    render json: { user: user_data}
  end

  def update
    user = current_user
    if user.update(profile_params)
      user_data = user.slice(:id, :name, :prefecture_id)
      user_data[:photo_url] = user.photo.attached? ? profile_photo_url : nil
      render status: :ok, json: { user: user_data }
    else
      render status: :unprocessable_content, json: { errors: user.errors.full_messages }
    end
  end

  def photo
    no_store
    photo = current_user.photo
    if photo.attached?
      variant = photo.variant(:profile).processed
      send_data variant.download, type: variant.variation.content_type, disposition: 'inline'
    else
      return head :not_found
    end
  end

  private

  def profile_params
    params.require(:user).permit(*PROFILE_FIELDS)
  end
end
