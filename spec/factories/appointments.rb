FactoryBot.define do
  factory :appointment do
    user
    service
    start_at { 1.day.from_now.change(hour: 10) }
    end_at { start_at + service.duration_minutes.minutes }
    timezone { 'America/Sao_Paulo' }
    status { 'pending_payment' }
  end
end
