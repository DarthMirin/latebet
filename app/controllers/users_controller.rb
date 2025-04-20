# app/controllers/users_controller.rb
class UsersController < ApplicationController
  before_action :require_admin, except: [ :logs ]
  before_action :set_user, only: [ :edit, :update, :destroy ]

  def index
    sort_column = params[:sort]&.in?([ "name", "subscription_end_date" ]) ? params[:sort] : "name"
    sort_direction = params[:direction]&.in?([ "asc", "desc" ]) ? params[:direction] : "asc"
    sort_column = "nickname" if sort_column == "name"

    @users = User.order(Arel.sql("#{sort_column} #{sort_direction} NULLS LAST"))
  end

  def logs
    unless current_user&.admin?
      redirect_to root_path, alert: "Access denied."
      return
    end
    @logs = UserLog.all
  end

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)
    if @user.save
      redirect_to users_path, notice: "User was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @user.update(user_params)
      redirect_to users_path, notice: "User was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @user.destroy
    redirect_to users_path, notice: "User was successfully deleted."
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def user_params
    params.require(:user).permit(:nickname, :login, :email, :role, :max_sessions, :password, :password_confirmation, :subscription_end_date)
  end

  def require_admin
    unless current_user&.admin?
      redirect_to root_path, alert: "Access denied."
    end
  end
end
