class CreateStatusChanges < ActiveRecord::Migration[8.1]
  def change
    create_table :status_changes do |t|
      t.references :ticket, null: false, foreign_key: true
      t.references :changed_by, null: false, foreign_key: { to_table: :users }
      t.string :from_status, null: false
      t.string :to_status, null: false
      t.datetime :created_at, null: false
    end
    add_check_constraint :status_changes, "from_status IN ('open', 'in_progress', 'resolved')", name: "status_changes_from_check"
    add_check_constraint :status_changes, "to_status IN ('open', 'in_progress', 'resolved')", name: "status_changes_to_check"
  end
end
