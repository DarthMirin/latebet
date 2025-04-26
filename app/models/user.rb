class User < ApplicationRecord
  has_secure_password
  belongs_to :event, optional: true
  has_many :user_sessions, dependent: :destroy
  has_many :user_logs, dependent: :destroy
  validates :login, presence: true, uniqueness: true
  validates :password, presence: true, length: { minimum: 6 }, allow_nil: true
  validates :role, inclusion: { in: %w[user admin main_admin] }

  def active_subscription?
    subscription_end_date.present? && subscription_end_date > Time.current
  end

  def admin?
    role == "admin"
  end

  def main_admin?
    role == "main_admin"
  end

  def remaining_subscription_time
    return { hours: 0, minutes: 0 } unless active_subscription?
    time_left = subscription_end_date - Time.current
    hours = (time_left / 3600).to_i
    minutes = ((time_left % 3600) / 60).to_i
    { hours: hours, minutes: minutes }
  end

  def session_token
    user_sessions.order(created_at: :desc).first&.session_token
  end
end
