class RemoveWebsocketPortFromEvents < ActiveRecord::Migration[8.0]
  def change
    remove_column :events, :websocket_port, :integer
  end
end
