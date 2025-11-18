class CreateAppointments < ActiveRecord::Migration[7.0]
  def change
    create_table :appointments do |t|
      t.references :user, foreign_key: true
      t.references :service, foreign_key: true
      t.datetime :start_at, null: false
      t.datetime :end_at, null: false
      t.string :timezone
      t.string :status, null: false, default: 'pending_payment'
      t.jsonb :metadata, default: {}
      t.timestamps
    end
    add_index :appointments, [:service_id, :start_at]
  end
end
