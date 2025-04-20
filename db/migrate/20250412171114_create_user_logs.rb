class CreateUserLogs < ActiveRecord::Migration[8.0]
  def change
    create_table :user_logs do |t|
      t.references :user, null: false, foreign_key: true
      t.string :login, null: false
      t.string :os
      t.string :ip
      t.string :page_url, null: false
      t.integer :time_spent, default: 0

      t.timestamps
    end
  end
end
