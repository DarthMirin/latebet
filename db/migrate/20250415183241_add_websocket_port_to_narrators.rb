class AddWebsocketPortToNarrators < ActiveRecord::Migration[8.0]
  def change
    add_column :narrators, :websocket_port, :integer
  end
end
