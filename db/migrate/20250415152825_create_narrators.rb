class CreateNarrators < ActiveRecord::Migration[8.0]
  def change
    create_table :narrators do |t|
      t.string :name
      t.string :discord_channel_id
      t.string :discord_bot_token

      t.timestamps
    end
  end
end
