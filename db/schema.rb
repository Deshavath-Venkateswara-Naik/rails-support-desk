# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_19_183858) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "comments", force: :cascade do |t|
    t.bigint "ticket_id", null: false
    t.bigint "user_id", null: false
    t.text "body", null: false
    t.boolean "internal", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["ticket_id"], name: "index_comments_on_ticket_id"
    t.index ["user_id"], name: "index_comments_on_user_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "status_changes", force: :cascade do |t|
    t.bigint "ticket_id", null: false
    t.bigint "changed_by_id", null: false
    t.string "from_status", null: false
    t.string "to_status", null: false
    t.datetime "created_at", null: false
    t.index ["changed_by_id"], name: "index_status_changes_on_changed_by_id"
    t.index ["ticket_id"], name: "index_status_changes_on_ticket_id"
    t.check_constraint "from_status::text = ANY (ARRAY['open'::character varying, 'in_progress'::character varying, 'resolved'::character varying]::text[])", name: "status_changes_from_check"
    t.check_constraint "to_status::text = ANY (ARRAY['open'::character varying, 'in_progress'::character varying, 'resolved'::character varying]::text[])", name: "status_changes_to_check"
  end

  create_table "tickets", force: :cascade do |t|
    t.string "title", null: false
    t.text "description", null: false
    t.string "priority", default: "medium", null: false
    t.string "status", default: "open", null: false
    t.bigint "customer_id", null: false
    t.bigint "agent_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["agent_id"], name: "index_tickets_on_agent_id"
    t.index ["customer_id"], name: "index_tickets_on_customer_id"
    t.index ["status"], name: "index_tickets_on_status"
    t.check_constraint "priority::text = ANY (ARRAY['low'::character varying, 'medium'::character varying, 'high'::character varying]::text[])", name: "tickets_priority_check"
    t.check_constraint "status::text = 'open'::text OR agent_id IS NOT NULL", name: "tickets_active_requires_agent_check"
    t.check_constraint "status::text = ANY (ARRAY['open'::character varying, 'in_progress'::character varying, 'resolved'::character varying]::text[])", name: "tickets_status_check"
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.string "name", null: false
    t.string "role", default: "customer", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
    t.check_constraint "role::text = ANY (ARRAY['customer'::character varying, 'agent'::character varying]::text[])", name: "users_role_check"
  end

  add_foreign_key "comments", "tickets"
  add_foreign_key "comments", "users"
  add_foreign_key "sessions", "users"
  add_foreign_key "status_changes", "tickets"
  add_foreign_key "status_changes", "users", column: "changed_by_id"
  add_foreign_key "tickets", "users", column: "agent_id"
  add_foreign_key "tickets", "users", column: "customer_id"
end
