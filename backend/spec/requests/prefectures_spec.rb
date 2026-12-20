require "rails_helper"

RSpec.describe "Prefectures", type: :request do
  describe "GET /api/v1/prefectures" do
    it "未ログインでも200を返し、全都道府県のidとnameだけをIDの昇順で返す" do
      first = FactoryBot.create(:prefecture, name: "沖縄県")
      second = FactoryBot.create(:prefecture, name: "北海道")

      get "/api/v1/prefectures", as: :json

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("application/json")
      expect(response.parsed_body).to eq([
        { "id" => first.id, "name" => first.name },
        { "id" => second.id, "name" => second.name }
      ])
    end

    it "都道府県が未登録の場合は200と空配列を返す" do
      get "/api/v1/prefectures", as: :json

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body).to eq([])
    end
  end
end
