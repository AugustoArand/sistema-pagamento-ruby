class CreateServices < ActiveRecord::Migration[7.0]
  def change
    create_table :services do |t|
      t.string :name, null: false
      t.integer :duration_minutes, null: false, default: 60
      t.integer :price_cents, null: false, default: 0
      t.string :currency, null: false, default: 'brl'
      t.timestamps
    end
  end
end
