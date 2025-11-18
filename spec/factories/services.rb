FactoryBot.define do
  factory :service do
    name { 'Corte masculino' }
    duration_minutes { 60 }
    price_cents { 5000 }
    currency { 'brl' }
  end
end
