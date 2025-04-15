# app/models/user.rb
class User < ApplicationRecord
  has_secure_password
  has_many :user_sessions, dependent: :destroy
  has_many :user_logs, dependent: :destroy

  validates :login, presence: true, uniqueness: true
  validates :email, uniqueness: true, allow_blank: true
  validates :role, inclusion: { in: %w[admin user] }
  validates :max_sessions, numericality: { greater_than_or_equal_to: 1 }

  def admin?
    role == "admin"
  end

  def subscription_active?
    subscription_end_date.present? && subscription_end_date >= Date.today
  end
end