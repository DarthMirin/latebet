class CreateEvents < ActiveRecord::Migration[8.0]
  def change
    create_table :events do |t|
      t.string :country, null: false
      t.string :city, null: false
      t.string :sport_type, null: false
      t.string :teams_or_athletes, null: false
      t.date :event_date, null: false
      t.time :event_time, null: false
      t.string :time_zone, null: false
      t.text :description
      t.references :narrator, null: false, foreign_key: true

      t.timestamps
    end

    add_index :events, :narrator_id
  end
end
