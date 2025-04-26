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

ActiveRecord::Schema[8.0].define(version: 2025_04_26_041450) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "events", force: :cascade do |t|
    t.string "country"
    t.string "city"
    t.string "sport_type"
    t.string "teams_or_athletes"
    t.date "event_date"
    t.time "event_time"
    t.string "time_zone"
    t.text "description"
    t.bigint "narrator_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["narrator_id"], name: "index_events_on_narrator_id"
  end

  create_table "narrators", force: :cascade do |t|
    t.string "name"
    t.string "discord_channel_id"
    t.string "discord_bot_token"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "websocket_port"
  end

  create_table "user_logs", force: :cascade do |t|
    t.bigint "user_id"
    t.string "os"
    t.string "ip"
    t.string "page_url", null: false
    t.integer "time_spent", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "session_token"
    t.index ["session_token"], name: "index_user_logs_on_session_token"
    t.index ["user_id"], name: "index_user_logs_on_user_id"
  end

  create_table "user_sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "session_token", null: false
    t.string "device_info"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["session_token"], name: "index_user_sessions_on_session_token", unique: true
    t.index ["user_id"], name: "index_user_sessions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "login", null: false
    t.string "password_digest", null: false
    t.string "nickname"
    t.string "email"
    t.string "role", default: "user", null: false
    t.datetime "subscription_end_date"
    t.integer "max_sessions", default: 1
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "event_id"
    t.index ["event_id"], name: "index_users_on_event_id"
  end

  add_foreign_key "events", "narrators"
  add_foreign_key "user_logs", "users"
  add_foreign_key "user_sessions", "users"
  add_foreign_key "users", "events"
end
