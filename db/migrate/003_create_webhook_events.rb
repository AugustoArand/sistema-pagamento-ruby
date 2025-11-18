class CreateWebhookEvents < ActiveRecord::Migration[7.0]
  def change
    create_table :webhook_events do |t|
      t.string :provider, null: false
      t.string :provider_event_id, null: false
      t.jsonb :payload, default: {}
      t.timestamps
    end
    add_index :webhook_events, [:provider, :provider_event_id], unique: true
  end
end
