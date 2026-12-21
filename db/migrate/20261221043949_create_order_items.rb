class CreateOrderItems < ActiveRecord::Migration[8.1]
  def change
    create_table :order_items do |t|
      t.references :order_request, null: false, foreign_key: true

      t.integer :position_number, null: false
      
      t.string :client_name, null: false
      t.string :supplier_name
      t.string :supplier_sku
      
      t.decimal :quantity, precision: 15, scale: 3, null: false
      t.string :unit, null: false
      
      t.bigint :unit_price_kopecks
      t.string :shipping_eta
      
      t.string :status, null: false

      t.timestamps
    end
    add_index :order_items, [:order_request_id, :position_number], unique: true

    add_check_constraint :order_items, "quantity > 0", name: "order_items_quantity_positive"
    add_check_constraint :order_items, "position_number > 0", name: "order_items_position_number_positive"
    add_check_constraint :order_items, "unit_price_kopecks IS NULL OR unit_price_kopecks >= 0", name: "order_items_price_non_negative"
  end
end
