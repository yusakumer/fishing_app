require "rails_helper"

RSpec.describe "Users::Passwords", type: :request do
  let!(:user) { FactoryBot.create(:user) }

  it "再設定の依頼に余分な項目があれば再設定トークンを発行しない" do
    expect {
      post "/api/v1/users/password", params: { user: { email: user.email, id: user.id } }, as: :json
    }.not_to change { user.reload.attributes }
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "有効な再設定トークンでも禁止項目が混ざれば更新しない" do
    token = user.send(:set_reset_password_token)
    expect {
      put "/api/v1/users/password",
          params: { user: { reset_password_token: token, password: "updated-password", id: user.id } }, as: :json
    }.not_to change { user.reload.attributes }
    expect(response).to have_http_status(:unprocessable_content)
  end
end
