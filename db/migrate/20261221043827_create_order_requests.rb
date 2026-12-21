class CreateOrderRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :order_requests do |t|
      t.references :customer, null: false, foreign_key: true

      t.string :number, null: false
      t.string :processing_status, null: false
      t.string :payment_status, null: false
      
      t.string :currency, null: false, default: "RUB"

      t.jsonb :payer, null: false

      t.string :invoice_number
      t.boolean :invoice_is_training, null: false, default: false
      t.text :invoice_note

      t.timestamps
    end
    add_index :order_requests, :number, unique: true
  end
end
