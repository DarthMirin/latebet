class CreateNarrators < ActiveRecord::Migration[8.0]
  def change
    create_table :narrators do |t|
      t.string :name, null: false
      t.string :discord_channel_id, null: false
      t.string :discord_bot_token, null: false
      t.integer :websocket_port, null: false

      t.timestamps
    end

    add_index :narrators, :websocket_port, unique: true
  end
end
