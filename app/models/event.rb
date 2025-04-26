class Event < ApplicationRecord
  belongs_to :narrator
  validates :country, :city, :sport_type, :teams_or_athletes, :event_date, :event_time, :time_zone, presence: true

  scope :active, -> { where("event_date + event_time >= ?", Time.current) }

  def full_datetime
    ActiveSupport::TimeZone[time_zone].parse("#{event_date} #{event_time}")
  end
end
