class Service < ApplicationRecord
  validates :name, :duration_minutes, :price_cents, :currency, presence: true
  has_many :appointments
end
