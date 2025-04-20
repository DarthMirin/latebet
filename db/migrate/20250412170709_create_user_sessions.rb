class CreateUserSessions < ActiveRecord::Migration[8.0]
  def change
    create_table :user_sessions do |t|
      t.references :user, null: false, foreign_key: true
      t.string :session_token, null: false
      t.string :device_info

      t.timestamps
    end

    add_index :user_sessions, :session_token, unique: true
  end
end
