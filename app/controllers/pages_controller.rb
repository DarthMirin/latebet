# app/controllers/pages_controller.rb
class PagesController < ApplicationController
  before_action :require_login
  before_action :require_active_subscription

  def home
  end

  def index
  end

  def about
  end
end