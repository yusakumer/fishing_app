require 'rails_helper'
require 'time'

RSpec.describe "Users::Registrations", type: :request do
  include ActiveSupport::Testing::TimeHelpers

  describe "POST /api/v1/users" do
    let(:prefecture) { FactoryBot.create(:prefecture) }

    context "入力が正しい場合" do
      let(:user_params) do
        FactoryBot.attributes_for(:user).merge(
          prefecture_id: prefecture.id
        )
      end

      it "指定できないIDを含むと登録も自動ログインもしない" do
        expect {
          post "/api/v1/users", params: { user: user_params.merge(id: 123) }, as: :json
        }.not_to change(User, :count)

        expect(response).to have_http_status(:unprocessable_content)
        expect(cookies["access_token"]).to be_blank
      end

      it "ユーザーが登録できる" do
        expect {
          post "/api/v1/users" , params: {user: user_params}, as: :json
        }.to change(User, :count).by(1)
        expect(response.status).to eq(201)
        registered_user = User.find_by!(email: user_params[:email])
        expect(response.parsed_body).to eq(
          "user" => {
            "id" => registered_user.id,
            "email" => user_params[:email],
            "name" => user_params[:name],
            "prefecture_id" => prefecture.id,
            "photo_url" => nil
          }
        )
      end

      it "登録時にCookieの有効期限を1日後に設定する" do
        freeze_time do
          post "/api/v1/users", params: { user: user_params }, as: :json
          expect(response).to have_http_status(:created)

          # 次のリクエストを送る前に、Cookieの期限をレスポンスから取り出す。
          cookie_headers = Array(response.headers["Set-Cookie"])
          access_token_cookie = cookie_headers.find do |header|
            header.start_with?("access_token=")
          end

          expect(access_token_cookie).to be_present

          expires_text = access_token_cookie[/expires=([^;]+)/i, 1]
          expect(expires_text).to be_present

          # HTTPの日付文字列を時刻へ変換し、1日後と一致するか確認する。
          expect(Time.httpdate(expires_text)).to eq(1.day.from_now)
        end
      end

      it "登録直後にログイン操作なしで本人として認証できる" do
        post "/api/v1/users", params: {user: user_params }, as: :json
        expect(cookies["access_token"]).to be_present
        get "/dev/auth_checks", as: :json
        expect(response).to have_http_status(:ok)
        user_id = User.find_by!(email: user_params[:email]).id
        puts(user_id)
        expect(response.parsed_body["user_id"]).to eq(user_id)


      end
    end

    context "メールアドレスが登録済みの場合" do
      let!(:existing_user) { FactoryBot.create(:user) }

      let(:user_params) do
        FactoryBot.attributes_for(:user).merge(
          email: existing_user.email,
          prefecture_id: existing_user.prefecture_id
        )
      end

      it "ユーザーを登録できない" do
        expect {
          post "/api/v1/users", params: { user: user_params }, as: :json
        }.not_to change(User, :count)

        expect(response.status).to eq(422)
        expect(response.parsed_body.keys).to eq(["errors"])
        expect(response.parsed_body["errors"]).to be_present
      end
    end

    context "名前が空の場合" do
      let(:user_params) do
        FactoryBot.attributes_for(:user).merge(
          name: "",
          prefecture_id: prefecture.id
        )
      end

      it "ユーザー登録できない" do
        expect {
          post "/api/v1/users", params: {user: user_params}, as: :json
        }.not_to change(User, :count)

        expect(response.status).to eq(422)
        expect(response.parsed_body.keys).to eq(["errors"])
        expect(response.parsed_body["errors"]).to be_present
      end
    end

    context "emailが空の場合" do
      let(:user_params) do
        FactoryBot.attributes_for(:user).merge(
          prefecture_id: prefecture.id,
          email: ""
        )
      end

      it "ユーザー登録できない" do
        expect {
          post "/api/v1/users", params: {user: user_params}, as: :json
        }.not_to change(User, :count)

        expect(response.status).to eq(422)
        expect(response.parsed_body.keys).to eq(["errors"])
        expect(response.parsed_body["errors"]).to be_present
      end
    end

    context "写真付き登録の場合" do
      
      let(:prefecture) {FactoryBot.create(:prefecture)}
      let(:photo) do
        fixture_file_upload(
          Rails.root.join("spec", "fixtures", "files", "profile.png"), Mime[:png].to_s
        )
      end
      let(:user_params) do
        FactoryBot.attributes_for(:user).merge(
          name: "写真付きテスト",
          email: "test@example.com",
          prefecture_id: prefecture.id,
          photo: photo
        )
      end
      
      it "写真へのURLが返る" do
        post "/api/v1/users",
             params: { user: user_params },
             headers: {"Accept" => Mime[:json].to_s}

        expect(response).to have_http_status(:created)
        expect(response.parsed_body["user"]["photo_url"]).to eq(profile_photo_url)
        
        registered_user = User.find_by!(email: user_params[:email])
        
        expect(registered_user.photo).to be_attached
        expect(registered_user.photo.download).to eq(
                                                    File.binread(Rails.root.join("spec/fixtures/files/profile.png"))
                                                  )
        
      end
    end
  end

  describe "PATCH /api/v1/users" do
    let(:user) { FactoryBot.create(:user) }

    before do
      post "/api/v1/users/sign_in", params: { user: { email: user.email, password: user.password } }, as: :json
      expect(response).to have_http_status(:ok)
    end

    it "現在のパスワードが正しければメールを変更して200を返す" do
      patch "/api/v1/users", params: { user: { email: "changed@example.com", current_password: user.password } }, as: :json
      expect(response).to have_http_status(:ok)
      expect(user.reload.email).to eq("changed@example.com")
    end

    it "現在のパスワードが間違っていたら更新に成功したと返さない" do
      expect {
        patch "/api/v1/users", params: { user: { email: "changed@example.com", current_password: "incorrect" } }, as: :json
      }.not_to change { user.reload.attributes }
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "プロフィール用の項目が混ざっていたらアカウントも変更しない" do
      expect {
        patch "/api/v1/users", params: { user: { name: "変更後", email: "changed@example.com", current_password: user.password } }, as: :json
      }.not_to change { user.reload.attributes }
      expect(response).to have_http_status(:unprocessable_content)
    end
  end
end
