class CreateTickets < ActiveRecord::Migration[8.1]
  def change
    create_table :tickets do |t|
      t.string :title, null: false
      t.text :description, null: false
      t.string :priority, null: false, default: "medium"
      t.string :status, null: false, default: "open"
      t.references :customer, null: false, foreign_key: { to_table: :users }
      t.references :agent, null: true, foreign_key: { to_table: :users }

      t.timestamps
    end
    add_index :tickets, :status
    add_check_constraint :tickets, "priority IN ('low', 'medium', 'high')", name: "tickets_priority_check"
    add_check_constraint :tickets, "status IN ('open', 'in_progress', 'resolved')", name: "tickets_status_check"
  end
end
