class UserSession < ApplicationRecord
  belongs_to :user
  validates :user_id, presence: true
  validates :session_token, presence: true, uniqueness: true
  before_validation :generate_session_token, on: :create
  private
  def generate_session_token
    self.session_token ||= SecureRandom.hex(16)
  end
end
