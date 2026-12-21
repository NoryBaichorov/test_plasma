class CreateCustomers < ActiveRecord::Migration[8.1]
  def change
    create_table :customers do |t|
      t.string :name, null: false
      t.string :inn, null: false
      t.string :kpp
      t.text :address, null: false
      t.string :email

      t.timestamps
    end
  end
end
