FactoryBot.define do
  factory :payment do
    appointment
    user
    provider { 'stripe' }
    provider_payment_id { "pi_#{SecureRandom.hex(8)}" }
    amount_cents { 5000 }
    currency { 'brl' }
    status { 'pending' }
  end
end
