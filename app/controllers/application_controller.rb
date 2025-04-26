class ApplicationController < ActionController::Base
  protect_from_forgery with: :exception
  helper_method :current_user, :current_user_session

  def current_user
    return @current_user if defined?(@current_user)
    @current_user = current_user_session&.user
  end

  def current_user_session
    return @current_user_session if defined?(@current_user_session)
    @current_user_session = UserSession.find_by(session_token: cookies.signed[:session_token])
  end

  def require_login
    redirect_to new_session_path, alert: "Please log in." unless current_user
  end

  def require_admin
    redirect_to root_path, alert: "Access denied." unless current_user&.admin? || current_user&.main_admin?
  end

  def require_active_subscription
    redirect_to root_path, alert: "Active subscription required." unless current_user&.active_subscription?
  end

  after_action :log_page_visit

  private

  def log_page_visit
    PageVisitLogger.log_visit(
      user: current_user,
      path: request.fullpath,
      ip: request.remote_ip,
      os: request.user_agent,
      session_token: cookies.signed[:session_token]
    )
  end
end
