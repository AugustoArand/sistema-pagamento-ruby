class Appointment < ApplicationRecord
  belongs_to :user, optional: true
  belongs_to :service, optional: true
  has_one :payment, dependent: :nullify

  enum status: {
    pending_payment: 'pending_payment',
    confirmed: 'confirmed',
    canceled: 'canceled',
    completed: 'completed'
  }

  validates :start_at, :end_at, presence: true

  validate :end_after_start

  def end_after_start
    return if end_at.blank? || start_at.blank?
    errors.add(:end_at, 'must be after start_at') if end_at <= start_at
  end
end
