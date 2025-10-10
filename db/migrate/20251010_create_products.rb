class CreateProducts < ActiveRecord::Migration[8.0]
  def change
    create_table :products do |t|
      t.string :name
      t.text :description
      t.decimal :price, precision: 10, scale: 2
      t.string :category
      t.string :brand
      t.integer :stock
      t.decimal :rating, precision: 3, scale: 2
      t.string :image_url
      t.boolean :featured, default: false
      t.string :sku
      t.string :color
      t.string :size

      t.timestamps
    end

    add_index :products, :category
    add_index :products, :brand
    add_index :products, :featured
  end
end

