# app/controllers/users_controller.rb
class UsersController < ApplicationController
  before_action :require_login
  before_action :require_admin
  before_action :set_user, only: [:show, :edit, :update, :destroy]
  before_action :prevent_main_admin_access, only: [:show, :edit, :update, :destroy]

  def index
    @users = User.where.not(id: 1).order(:login)
  end

  def show
  end

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)
    if @user.save
      redirect_to users_path, notice: "User created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @user.update(user_params)
      redirect_to users_path, notice: "User updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @user.admin?
      redirect_to users_path, alert: "Admins cannot be deleted."
    else
      @user.destroy
      redirect_to users_path, notice: "User deleted successfully."
    end
  end

  def logs
    @logs = UserLog.all.order(created_at: :desc)
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def user_params
    params.require(:user).permit(:login, :password, :password_confirmation, :nickname, :email, :role, :subscription_end_date, :max_sessions)
  end

  def require_admin
    unless current_user&.admin?
      redirect_to root_path, alert: "You are not authorized."
    end
  end

  def prevent_main_admin_access
    if @user.id == 1
      redirect_to users_path, alert: "Main admin cannot be edited or deleted."
    end
  end
end