# app/models/user_log.rb
class UserLog < ApplicationRecord
  belongs_to :user

  validates :login, presence: true
  validates :page_url, presence: true
  validates :time_spent, numericality: { greater_than_or_equal_to: 0 }
end
