class SessionsController < ApplicationController
  def new
  end

  def create
    user = User.find_by(login: params[:login])
    if user&.authenticate(params[:password])
      if user.subscription_active? || user.admin?
        ActiveRecord::Base.transaction do
          if user.user_sessions.count >= user.max_sessions
            oldest_session = user.user_sessions.order(:created_at).first
            oldest_session.destroy
          end
          session_record = user.user_sessions.create!(device_info: request.user_agent)
          session[:session_token] = session_record.session_token
        end
        redirect_to root_path, notice: "Successful login."
      else
        flash.now[:alert] = "Your subscription has expired."
        render :new, status: :forbidden
      end
    else
      flash.now[:alert] = "Invalid login or password."
      render :new, status: :unprocessable_entity
    end
  rescue StandardError => e
    Rails.logger.error "Ошибка создания сессии: #{e.message}"
    flash.now[:alert] = "An error occurred during login. Please try again."
    render :new, status: :internal_server_error
  end

def destroy
  if current_user_session
    if session[:current_log_id]
      previous_log = UserLog.find_by(id: session[:current_log_id])
      previous_log&.update(time_spent: (Time.now - previous_log.created_at).to_i)
    end
    current_user_session.destroy
  end
  session[:session_token] = nil
  redirect_to root_path, notice: "You have successfully logged out."
rescue StandardError => e
  Rails.logger.error "Ошибка при выходе: #{e.message}"
  flash.now[:alert] = "Failed to log out. Please try again."
  render :new
end

  private

  def current_user_session
    return unless session[:session_token]
    Rails.logger.debug "Looking for session with token: #{session[:session_token]}"
    @current_user_session ||= UserSession.find_by(session_token: session[:session_token])
  end
end
