# app/controllers/application_controller.rb
class ApplicationController < ActionController::Base
  before_action :ensure_active_session
  before_action :log_page_visit, if: :logged_in?

  helper_method :current_user, :logged_in?

  private

  def current_user
    @current_user ||= current_user_session&.user
  end

  def current_user_session
    return unless session[:session_token]
    @current_user_session ||= UserSession.find_by(session_token: session[:session_token])
  end

  def logged_in?
    current_user.present?
  end

  def require_login
    unless logged_in?
      redirect_to new_session_path, alert: "Please log in."
    end
  end

  def require_active_subscription
    if current_user && !current_user.admin? && !current_user.subscription_active?
      redirect_to root_path, alert: "Your subscription has expired."
    end
  end

  def ensure_active_session
    if logged_in? && !current_user_session
      session[:session_token] = nil
      redirect_to root_path, alert: "Your session was terminated due to a new login."
    end
  end

  def log_page_visit
    return unless request.get? && !request.xhr?
    return if current_user&.id == 1 # Пропускаем для id = 1

    # Обновляем время предыдущего лога
    if session[:current_log_id]
      previous_log = UserLog.find_by(id: session[:current_log_id])
      if previous_log
        previous_log.update!(
          time_spent: (Time.now - previous_log.created_at).to_i
        )
      end
    end

    # Создаем новый лог
    user_agent = request.user_agent&.downcase || "unknown"
    Rails.logger.debug "User-Agent: #{user_agent}"

    os = case user_agent
         when /windows/ then "Windows"
         when /macintosh|mac os x/ then "MacOS"
         when /linux/ then "Linux"
         when /android/ then "Android"
         when /iphone|ipad/ then "iOS"
         else "Unknown"
         end

    browser = case user_agent
              when /chrome/ then "Chrome"
              when /firefox/ then "Firefox"
              when /edg/ then "Edge"
              when /opera/ then "Opera"
              when /safari/ then "Safari" unless user_agent.include?("chrome")
              else "Unknown"
              end

    Rails.logger.debug "OS: #{os}, Browser: #{browser}"

    os_browser = "#{os} / #{browser}"

    log = current_user.user_logs.create!(
      login: current_user.login,
      os: os_browser,
      ip: request.remote_ip,
      page_url: request.path
    )

    Rails.logger.debug "Logged os_browser: #{os_browser}"

    session[:current_log_id] = log.id
  end
end