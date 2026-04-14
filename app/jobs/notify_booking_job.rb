# Sends appointment event notifications via notification_service (async).
class NotifyBookingJob < ApplicationJob
  queue_as :notifications

  NOTIFICATION_URL = ENV.fetch('NOTIFICATION_SERVICE_URL', 'http://localhost:3005')

  def perform(appointment_id, event)
    appointment = Appointment.find_by(id: appointment_id)
    return unless appointment

    conn = Faraday.new(url: NOTIFICATION_URL) do |f|
      f.request :json
      f.response :json
      f.adapter Faraday.default_adapter
    end

    conn.post('/api/v1/notifications', {
      user_id:    appointment.customer_id,
      event:      event,
      channel:    'email',
      subject:    subject_for(event),
      body:       body_for(appointment, event),
      metadata:   { appointment_id: appointment.id }
    })
  rescue Faraday::Error => e
    Rails.logger.error("NotifyBookingJob failed for appointment #{appointment_id}: #{e.message}")
    raise  # re-raise so Sidekiq can retry
  end

  private

  def subject_for(event)
    {
      'created'   => 'Your appointment has been booked',
      'confirmed' => 'Your appointment is confirmed',
      'cancelled' => 'Your appointment has been cancelled',
      'completed' => 'Thank you for visiting us!'
    }[event] || 'Appointment update'
  end

  def body_for(appointment, event)
    "Appointment ##{appointment.id} scheduled at #{appointment.scheduled_at.strftime('%d %b %Y %H:%M')} is now #{event}."
  end
end
