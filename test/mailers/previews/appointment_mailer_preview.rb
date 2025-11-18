require 'ostruct'

class AppointmentMailerPreview < ActionMailer::Preview
  def confirmed_email
    user = OpenStruct.new(name: 'Cliente Demo', email: 'cliente@example.com')
    service = OpenStruct.new(name: 'Corte masculino')
    appointment = OpenStruct.new(user: user, service: service, start_at: Time.current, timezone: 'America/Sao_Paulo')

    AppointmentMailer.with(appointment: appointment).confirmed_email
  end

  def canceled_payment_timeout
    user = OpenStruct.new(name: 'Cliente Demo', email: 'cliente@example.com')
    service = OpenStruct.new(name: 'Corte masculino')
    appointment = OpenStruct.new(user: user, service: service, start_at: Time.current, timezone: 'America/Sao_Paulo')

    AppointmentMailer.with(appointment: appointment).canceled_payment_timeout
  end
end
