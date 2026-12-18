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

ActiveRecord::Schema[7.0].define(version: 2026_12_18_003748) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "audit_logs", force: :cascade do |t|
    t.bigint "user_id"
    t.bigint "organization_id"
    t.string "action", null: false
    t.string "resource_type"
    t.integer "resource_id"
    t.jsonb "metadata", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id", "created_at"], name: "index_audit_logs_on_organization_id_and_created_at"
    t.index ["organization_id"], name: "index_audit_logs_on_organization_id"
    t.index ["user_id"], name: "index_audit_logs_on_user_id"
  end

  create_table "email_logs", force: :cascade do |t|
    t.integer "kind", null: false
    t.integer "status", default: 0, null: false
    t.string "recipient_email", null: false
    t.bigint "recipient_id"
    t.bigint "sent_by_id"
    t.bigint "project_id"
    t.bigint "task_id"
    t.string "subject", null: false
    t.text "body"
    t.jsonb "data", default: {}, null: false
    t.text "error_message"
    t.string "dedupe_key"
    t.datetime "sent_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_email_logs_on_created_at"
    t.index ["dedupe_key", "recipient_email"], name: "index_email_logs_on_dedupe", unique: true, where: "(dedupe_key IS NOT NULL)"
    t.index ["kind", "status"], name: "index_email_logs_on_kind_and_status"
    t.index ["project_id"], name: "index_email_logs_on_project_id"
    t.index ["recipient_id"], name: "index_email_logs_on_recipient_id"
    t.index ["sent_by_id"], name: "index_email_logs_on_sent_by_id"
    t.index ["task_id"], name: "index_email_logs_on_task_id"
  end

  create_table "memberships", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "organization_id", null: false
    t.integer "role", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id"], name: "index_memberships_on_organization_id"
    t.index ["user_id", "organization_id"], name: "index_memberships_on_user_id_and_organization_id", unique: true
    t.index ["user_id"], name: "index_memberships_on_user_id"
  end

  create_table "organizations", force: :cascade do |t|
    t.string "name"
    t.string "plan", default: "free"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "progress_updates", force: :cascade do |t|
    t.bigint "task_id", null: false
    t.bigint "user_id", null: false
    t.text "note"
    t.string "from_status"
    t.string "to_status"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["task_id", "created_at"], name: "index_progress_updates_on_task_id_and_created_at"
    t.index ["task_id"], name: "index_progress_updates_on_task_id"
    t.index ["user_id"], name: "index_progress_updates_on_user_id"
  end

  create_table "project_documents", force: :cascade do |t|
    t.bigint "project_id", null: false
    t.bigint "uploaded_by_id"
    t.string "title", null: false
    t.text "description"
    t.integer "category", default: 5, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["category"], name: "index_project_documents_on_category"
    t.index ["project_id", "created_at"], name: "index_project_documents_on_project_id_and_created_at"
    t.index ["project_id"], name: "index_project_documents_on_project_id"
    t.index ["uploaded_by_id"], name: "index_project_documents_on_uploaded_by_id"
  end

  create_table "project_servers", force: :cascade do |t|
    t.bigint "project_id", null: false
    t.bigint "server_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["project_id", "server_id"], name: "index_project_servers_on_project_id_and_server_id", unique: true
    t.index ["project_id"], name: "index_project_servers_on_project_id"
    t.index ["server_id"], name: "index_project_servers_on_server_id"
  end

  create_table "project_teams", force: :cascade do |t|
    t.bigint "project_id", null: false
    t.bigint "team_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["project_id", "team_id"], name: "index_project_teams_on_project_id_and_team_id", unique: true
    t.index ["project_id"], name: "index_project_teams_on_project_id"
    t.index ["team_id"], name: "index_project_teams_on_team_id"
  end

  create_table "projects", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "description"
    t.date "start_date"
    t.date "due_date"
    t.integer "status", default: 0, null: false
    t.datetime "archived_at"
    t.bigint "created_by_id"
    t.index "lower((name)::text)", name: "index_projects_on_lower_name", unique: true
    t.index ["created_by_id"], name: "index_projects_on_created_by_id"
    t.index ["due_date"], name: "index_projects_on_due_date"
    t.index ["status"], name: "index_projects_on_status"
  end

  create_table "servers", force: :cascade do |t|
    t.string "name", null: false
    t.integer "kind", default: 1, null: false
    t.integer "environment", default: 0, null: false
    t.string "hostname"
    t.string "ip_address"
    t.integer "status", default: 0, null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "lower((hostname)::text)", name: "index_servers_on_lower_hostname", unique: true, where: "(hostname IS NOT NULL)"
    t.index "lower((name)::text)", name: "index_servers_on_lower_name", unique: true
    t.index ["environment"], name: "index_servers_on_environment"
    t.index ["status"], name: "index_servers_on_status"
  end

  create_table "tasks", force: :cascade do |t|
    t.bigint "project_id", null: false
    t.bigint "team_id", null: false
    t.bigint "assignee_id"
    t.bigint "created_by_id"
    t.string "title", null: false
    t.text "description"
    t.integer "status", default: 0, null: false
    t.integer "priority", default: 1, null: false
    t.date "due_date"
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["assignee_id"], name: "index_tasks_on_assignee_id"
    t.index ["created_by_id"], name: "index_tasks_on_created_by_id"
    t.index ["due_date"], name: "index_tasks_on_due_date"
    t.index ["project_id"], name: "index_tasks_on_project_id"
    t.index ["status"], name: "index_tasks_on_status"
    t.index ["team_id"], name: "index_tasks_on_team_id"
  end

  create_table "team_memberships", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "team_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["team_id"], name: "index_team_memberships_on_team_id"
    t.index ["user_id", "team_id"], name: "index_team_memberships_on_user_id_and_team_id", unique: true
    t.index ["user_id"], name: "index_team_memberships_on_user_id"
  end

  create_table "teams", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.bigint "parent_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_teams_on_top_level_name", unique: true, where: "(parent_id IS NULL)"
    t.index ["parent_id", "name"], name: "index_teams_on_parent_id_and_name", unique: true
    t.index ["parent_id"], name: "index_teams_on_parent_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "role", default: 0, null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role"], name: "index_users_on_single_super_admin", unique: true, where: "(role = 3)"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "audit_logs", "organizations"
  add_foreign_key "audit_logs", "users"
  add_foreign_key "email_logs", "projects", on_delete: :nullify
  add_foreign_key "email_logs", "tasks", on_delete: :nullify
  add_foreign_key "email_logs", "users", column: "recipient_id", on_delete: :nullify
  add_foreign_key "email_logs", "users", column: "sent_by_id", on_delete: :nullify
  add_foreign_key "memberships", "organizations"
  add_foreign_key "memberships", "users"
  add_foreign_key "progress_updates", "tasks"
  add_foreign_key "progress_updates", "users"
  add_foreign_key "project_documents", "projects"
  add_foreign_key "project_documents", "users", column: "uploaded_by_id"
  add_foreign_key "project_servers", "projects"
  add_foreign_key "project_servers", "servers"
  add_foreign_key "project_teams", "projects"
  add_foreign_key "project_teams", "teams"
  add_foreign_key "projects", "users", column: "created_by_id"
  add_foreign_key "tasks", "projects"
  add_foreign_key "tasks", "teams"
  add_foreign_key "tasks", "users", column: "assignee_id"
  add_foreign_key "tasks", "users", column: "created_by_id"
  add_foreign_key "team_memberships", "teams"
  add_foreign_key "team_memberships", "users"
  add_foreign_key "teams", "teams", column: "parent_id"
end
