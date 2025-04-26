class CreateUserLogs < ActiveRecord::Migration[8.0]
  def change
    create_table :user_logs do |t|
      t.references :user, null: false, foreign_key: true
      t.string :os
      t.string :ip
      t.string :page_url, null: false
      t.integer :time_spent, null: false, default: 0
      t.string :session_token

      t.timestamps
    end

    add_index :user_logs, :user_id
    add_index :user_logs, :session_token
  end
end
