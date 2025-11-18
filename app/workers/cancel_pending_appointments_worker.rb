class CancelPendingAppointmentsWorker
  include Sidekiq::Worker

  def perform(expire_minutes = 30)
    cutoff = Time.current - expire_minutes.minutes
    Appointment.where(status: 'pending_payment').where('created_at < ?', cutoff).find_each do |apt|
      Appointment.transaction do
        apt.update!(status: 'canceled')
        apt.payment&.update!(status: 'canceled')
        AppointmentMailer.with(appointment: apt).canceled_payment_timeout.deliver_later
      end
    end
  end
end
