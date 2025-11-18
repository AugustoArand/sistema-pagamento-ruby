class Payment < ApplicationRecord
  belongs_to :appointment, optional: true
  belongs_to :user, optional: true

  enum status: {
    pending: 'pending',
    succeeded: 'succeeded',
    failed: 'failed',
    refunded: 'refunded',
    canceled: 'canceled'
  }

  validates :provider, :amount_cents, :currency, presence: true

  def mark_succeeded!(provider_payload = nil)
    transaction do
      update!(status: 'succeeded', raw_payload: provider_payload)
      if appointment.present? && appointment.pending_payment?
        appointment.update!(status: 'confirmed')
      end
    end
  end
end
