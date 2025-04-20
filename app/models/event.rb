class Event < ApplicationRecord
  belongs_to :narrator
  validates :country, :city, :sport_type, :teams_or_athletes, :event_date, :event_time, :time_zone, presence: true
end
