class PrefecturesController < ApplicationController

  def index
    prefectures = Prefecture.select(:id, :name).order(:id)
    render status: :ok, json: prefectures
  end
end
