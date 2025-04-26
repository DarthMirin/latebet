class AddSessionTokenToUserLogs < ActiveRecord::Migration[8.0]
  def change
    add_column :user_logs, :session_token, :string
    add_index :user_logs, :session_token
  end
end
