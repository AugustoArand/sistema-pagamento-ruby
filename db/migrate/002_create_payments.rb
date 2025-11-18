class CreatePayments < ActiveRecord::Migration[7.0]
  def change
    create_table :payments do |t|
      t.references :appointment, foreign_key: true
      t.references :user, foreign_key: true
      t.string :provider, null: false
      t.string :provider_payment_id
      t.integer :amount_cents, null: false
      t.string :currency, null: false, default: 'brl'
      t.string :status, null: false, default: 'pending'
      t.jsonb :raw_payload, default: {}
      t.string :idempotency_key
      t.timestamps
    end
    add_index :payments, :provider_payment_id, unique: true
    add_index :payments, :idempotency_key
  end
end
