class AppointmentMailer < ApplicationMailer
  def confirmed_email
    @appointment = params[:appointment]
    mail(to: @appointment.user.email, subject: 'Agendamento confirmado')
  end

  def canceled_payment_timeout
    @appointment = params[:appointment]
    mail(to: @appointment.user.email, subject: 'Agendamento cancelado por falta de pagamento')
  end
end
