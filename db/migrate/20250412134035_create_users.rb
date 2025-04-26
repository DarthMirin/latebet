class CreateUsers < ActiveRecord::Migration[8.0]
  def change
    create_table :users do |t|
      t.string :login, null: false
      t.string :password_digest, null: false
      t.string :nickname
      t.string :email
      t.string :role, null: false, default: "user"
      t.datetime :subscription_end_date
      t.integer :max_sessions, null: false, default: 1
      t.references :event, foreign_key: true

      t.timestamps
    end

    add_index :users, :login, unique: true
    add_index :users, :event_id
  end
end
