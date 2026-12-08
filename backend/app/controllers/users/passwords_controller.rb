class Users::PasswordsController < Devise::PasswordsController
  wrap_parameters false

  before_action only: :create do
    validate_user_input(:email)
  end

  before_action only: :update do
    validate_user_input(:reset_password_token, :password, :password_confirmation)
  end
end
