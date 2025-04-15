# app/controllers/sessions_controller.rb
class SessionsController < ApplicationController
  def new
  end

  def create
    user = User.find_by(login: params[:login])
    if user&.authenticate(params[:password])
      if user.subscription_active? || user.admin?
        # Проверяем количество активных сессий
        if user.user_sessions.count >= user.max_sessions
          # Удаляем самую старую сессию
          oldest_session = user.user_sessions.order(:created_at).first
          oldest_session.destroy
        end

        # Создаем новую сессию
        session_record = user.user_sessions.create!(
          device_info: request.user_agent
        )
        session[:session_token] = session_record.session_token

        Rails.logger.debug "Session token set: #{session[:session_token]}"
        Rails.logger.debug "Session after set: #{session.inspect}"

        redirect_to root_path, notice: "Logged in successfully."
      else
        flash.now[:alert] = "Your subscription has expired."
        render :new, status: :unprocessable_entity
      end
    else
      flash.now[:alert] = "Invalid login or password."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    if current_user_session
      # Обновляем время последнего лога
      if session[:current_log_id]
        previous_log = UserLog.find_by(id: session[:current_log_id])
        if previous_log
          previous_log.update!(
            time_spent: (Time.now - previous_log.created_at).to_i
          )
        end
        session[:current_log_id] = nil
      end

      current_user_session.destroy
      session[:session_token] = nil
    end
    redirect_to root_path, notice: "Logged out successfully."
  end

  private

  def current_user_session
    return unless session[:session_token]
    @current_user_session ||= UserSession.find_by(session_token: session[:session_token])
  end
end