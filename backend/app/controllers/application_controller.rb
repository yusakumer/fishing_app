class ApplicationController < ActionController::API
  include ActionController::Cookies

  private

  # 各APIが受け付けるuser項目を確認し、保存前にリクエスト全体を拒否する。
  def validate_user_input(*allowed_keys)
    input = params[:user]
    extra_keys = params.keys - %w[controller action format user]

    if extra_keys.any? || !input.is_a?(ActionController::Parameters) || input.empty?
      render json: { errors: ["user内に入力項目を指定してください"] }, status: :unprocessable_content
    elsif (input.keys - input.permit(*allowed_keys).keys).any?
      render json: { errors: ["指定できない項目または入力形式が含まれています"] }, status: :unprocessable_content
    elsif input.key?(:photo) && !input[:photo].is_a?(ActionDispatch::Http::UploadedFile)
      render json: { errors: ["写真はファイルで送信してください"] }, status: :unprocessable_content
    end
  end
end
