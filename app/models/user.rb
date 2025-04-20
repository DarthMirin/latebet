class User < ApplicationRecord
  has_secure_password

  validates :login, presence: true, uniqueness: true
  validates :email, uniqueness: true, allow_nil: true
  validates :role, presence: true
  validates :max_sessions, numericality: { greater_than_or_equal_to: 1 }

  has_many :user_sessions, dependent: :destroy
  has_many :user_logs, dependent: :destroy

  def admin?
    role == "admin"
  end

  def main_admin?
    role == "main_admin"
  end

  def subscription_active?
    subscription_end_date.nil? || subscription_end_date >= Date.today
  end
end
