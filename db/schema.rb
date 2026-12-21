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

ActiveRecord::Schema[8.1].define(version: 2026_12_21_044141) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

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

  create_table "customers", force: :cascade do |t|
    t.string "name", null: false
    t.string "inn", null: false
    t.string "kpp"
    t.text "address", null: false
    t.string "email"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "order_items", force: :cascade do |t|
    t.bigint "order_request_id", null: false
    t.integer "position_number", null: false
    t.string "client_name", null: false
    t.string "supplier_name"
    t.string "supplier_sku"
    t.decimal "quantity", precision: 15, scale: 3, null: false
    t.string "unit", null: false
    t.bigint "unit_price_kopecks"
    t.string "shipping_eta"
    t.string "status", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["order_request_id", "position_number"], name: "index_order_items_on_order_request_id_and_position_number", unique: true
    t.index ["order_request_id"], name: "index_order_items_on_order_request_id"
    t.check_constraint "position_number > 0", name: "order_items_position_number_positive"
    t.check_constraint "quantity > 0::numeric", name: "order_items_quantity_positive"
    t.check_constraint "unit_price_kopecks IS NULL OR unit_price_kopecks >= 0", name: "order_items_price_non_negative"
  end

  create_table "order_requests", force: :cascade do |t|
    t.bigint "customer_id", null: false
    t.string "number", null: false
    t.string "processing_status", null: false
    t.string "payment_status", null: false
    t.string "currency", default: "RUB", null: false
    t.jsonb "payer", null: false
    t.string "invoice_number"
    t.boolean "invoice_is_training", default: false, null: false
    t.text "invoice_note"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["customer_id"], name: "index_order_requests_on_customer_id"
    t.index ["number"], name: "index_order_requests_on_number", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "order_items", "order_requests"
  add_foreign_key "order_requests", "customers"
end
