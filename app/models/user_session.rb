# app/models/user_session.rb
class UserSession < ApplicationRecord
  belongs_to :user
  validates :session_token, presence: true, uniqueness: true
  validates :user_id, presence: true
  before_validation :generate_session_token, on: :create

  def self.cleanup_expired
    where("created_at < ?", 1.week.ago).destroy_all
  end

  private

  def generate_session_token
    self.session_token ||= SecureRandom.urlsafe_base64(32)
  end
end
