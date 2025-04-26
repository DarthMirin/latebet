class UsersController < ApplicationRecord
  before_action :require_login
  before_action :require_admin, only: [ :index, :new, :create, :edit, :update, :destroy, :grant_event_subscription ]
  before_action :set_user, only: [ :edit, :update, :destroy, :grant_event_subscription ]

  def index
    @users = User.all
  end

  def logs
    @user_logs = UserLog.includes(:user).order(created_at: :desc)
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
    @user.destroy
    redirect_to users_path, notice: "User deleted successfully."
  end

  def grant_event_subscription
    event = Event.find(params[:event_id])
    @user.update(event_id: event.id, subscription_end_date: 1.year.from_now)
    redirect_to users_path, notice: "Subscription granted successfully."
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def user_params
    params.require(:user).permit(:login, :password, :password_confirmation, :nickname, :email, :role, :subscription_end_date, :event_id)
  end
end
