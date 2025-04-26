class SessionsController < ApplicationController
  def new
    @user_session = UserSession.new
  end

  def create
    user = User.find_by(login: params[:user_session][:login])
    if user && user.authenticate(params[:user_session][:password])
      @user_session = UserSession.new(user_id: user.id, session_token: SecureRandom.hex(16))
      if @user_session.save
        cookies.signed[:session_token] = {
          value: @user_session.session_token,
          expires: 1.month.from_now,
          httponly: true
        }
        redirect_to root_path, notice: "Logged in successfully."
      else
        @user_session = UserSession.new
        flash.now[:alert] = "Failed to create session."
        render :new, status: :unprocessable_entity
      end
    else
      @user_session = UserSession.new
      flash.now[:alert] = "Invalid login or password."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    current_user_session&.destroy
    cookies.delete(:session_token)
    redirect_to root_path, notice: "Logged out successfully."
  end
end
