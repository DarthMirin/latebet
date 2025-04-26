class PageVisitLogger
  def self.log_visit(user: nil, path:, ip:, os:, session_token: nil)
    return if path.blank? || path.start_with?("/assets", "/rails")
    return unless user

    if session_token
      previous_log = UserLog.where(user_id: user.id, session_token: session_token).order(created_at: :desc).first
      if previous_log
        time_spent = (Time.current - previous_log.created_at).to_i
        previous_log.update(time_spent: time_spent, updated_at: Time.current)
      end
    end

    UserLog.create(
      user_id: user.id,
      os: os.presence || "Unknown",
      ip: ip.presence || "Unknown",
      page_url: path,
      time_spent: 0,
      session_token: session_token,
      created_at: Time.current,
      updated_at: Time.current
    )
  rescue ActiveRecord::RecordInvalid, ActiveRecord::NotNullViolation => e
    Rails.logger.error("Failed to create UserLog: #{e.message}")
    nil
  end
end
