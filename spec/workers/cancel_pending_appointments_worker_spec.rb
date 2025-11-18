require 'rails_helper'

RSpec.describe CancelPendingAppointmentsWorker, type: :worker do
  it 'cancels appointments older than cutoff' do
    apt = create(:appointment, status: 'pending_payment', created_at: 2.days.ago)
    create(:payment, appointment: apt, status: 'pending')

    described_class.new.perform(60*24) # expire after 1 day (minutes)

    expect(apt.reload.status).to eq('canceled')
    expect(apt.payment.reload.status).to eq('canceled')
  end
end
