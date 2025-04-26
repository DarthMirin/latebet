class AddEventReferenceToUsers < ActiveRecord::Migration[8.0]
  def change
    add_reference :users, :event, foreign_key: true
  end
end
