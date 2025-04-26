class UserLog < ApplicationRecord
  belongs_to :user
  validates :page_url, presence: true
  validates :ip, presence: true, allow_blank: true
  validates :os, presence: true, allow_blank: true
  validates :time_spent, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
end
