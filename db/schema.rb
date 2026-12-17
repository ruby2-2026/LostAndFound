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

ActiveRecord::Schema[8.1].define(version: 2026_12_17_060000) do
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

  create_table "admins", force: :cascade do |t|
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "chat_messages", force: :cascade do |t|
    t.bigint "conversation_id", null: false
    t.string "sender", null: false
    t.text "body", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["conversation_id"], name: "index_chat_messages_on_conversation_id"
  end

  create_table "conversations", force: :cascade do |t|
    t.bigint "item_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["item_id"], name: "index_conversations_on_item_id"
  end

  create_table "items", force: :cascade do |t|
    t.string "kind", null: false
    t.string "title", null: false
    t.string "category", null: false
    t.string "place", null: false
    t.date "occurred_on", null: false
    t.text "description"
    t.boolean "resolved", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "storage_place"
    t.decimal "map_x", precision: 5, scale: 2
    t.decimal "map_y", precision: 5, scale: 2
    t.index ["occurred_on"], name: "index_items_on_occurred_on"
    t.index ["resolved", "kind", "category"], name: "index_items_on_resolved_and_kind_and_category"
  end

  create_table "notifications", force: :cascade do |t|
    t.integer "item_id", null: false
    t.integer "conversation_id"
    t.integer "related_item_id"
    t.string "audience", null: false
    t.string "kind", null: false
    t.string "message", null: false
    t.datetime "read_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["audience", "conversation_id", "read_at"], name: "idx_on_audience_conversation_id_read_at_79b01e7de6"
    t.index ["audience", "item_id", "read_at"], name: "index_notifications_on_audience_and_item_id_and_read_at"
    t.index ["conversation_id"], name: "index_notifications_on_conversation_id"
    t.index ["item_id"], name: "index_notifications_on_item_id"
    t.index ["related_item_id"], name: "index_notifications_on_related_item_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "chat_messages", "conversations"
  add_foreign_key "conversations", "items"
  add_foreign_key "notifications", "conversations"
  add_foreign_key "notifications", "items"
  add_foreign_key "notifications", "items", column: "related_item_id"
end
