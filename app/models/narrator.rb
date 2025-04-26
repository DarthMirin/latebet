class Narrator < ApplicationRecord
    has_many :events, dependent: :restrict_with_error
    validates :name, :discord_channel_id, :discord_bot_token, :websocket_port, presence: true
    validates :websocket_port, uniqueness: true, numericality: { greater_than: 1024, less_than_or_equal_to: 65535 }
end
