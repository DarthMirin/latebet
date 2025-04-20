class CreateEvents < ActiveRecord::Migration[8.0]
  def change
    create_table :events do |t|
      t.string :country
      t.string :city
      t.string :sport_type
      t.string :teams_or_athletes
      t.date :event_date
      t.time :event_time
      t.string :time_zone
      t.text :description
      t.references :narrator, null: false, foreign_key: true
      t.integer :websocket_port

      t.timestamps
    end
  end
end
