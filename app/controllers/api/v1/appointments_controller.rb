module Api
  module V1
    class AppointmentsController < ApplicationController
      before_action :set_appointment, only: [:show, :update, :confirm, :cancel, :complete]

      # GET /api/v1/appointments
      def index
        appointments = case current_user_role
                       when 'admin'
                         Appointment.all
                       when 'salon_owner', 'staff'
                         Appointment.where(salon_id: params[:salon_id])
                       else
                         Appointment.where(customer_id: current_user_id)
                       end

        appointments = appointments
                         .order(scheduled_at: :desc)
                         .then { |q| params[:status].present? ? q.by_status(params[:status]) : q }

        render json: { appointments: appointments.map { |a| serialize(a) }, total: appointments.count }
      end

      # GET /api/v1/appointments/:id
      def show
        render json: { appointment: serialize(@appointment) }
      end

      # POST /api/v1/appointments
      def create
        # Verify the time slot is still available
        slot = TimeSlot.find_by(
          salon_id:   appointment_params[:salon_id],
          staff_id:   appointment_params[:staff_id],
          start_time: appointment_params[:scheduled_at],
          available:  true
        )
        return render_error('Selected time slot is not available', :unprocessable_entity) unless slot

        appointment = Appointment.new(appointment_params.merge(customer_id: current_user_id, status: 'pending'))

        if appointment.save
          slot.update!(available: false)
          # Fire async notification
          NotifyBookingJob.perform_later(appointment.id, 'created')
          render json: { message: 'Appointment booked', appointment: serialize(appointment) }, status: :created
        else
          render_error(appointment.errors.full_messages, :unprocessable_entity)
        end
      end

      # PUT /api/v1/appointments/:id
      def update
        return render_error('Only pending appointments can be updated', :unprocessable_entity) unless @appointment.pending?
        return render_error('Forbidden', :forbidden) unless @appointment.customer_id == current_user_id || current_user_role == 'admin'

        if @appointment.update(appointment_params)
          render json: { message: 'Appointment updated', appointment: serialize(@appointment) }
        else
          render_error(@appointment.errors.full_messages, :unprocessable_entity)
        end
      end

      # PATCH /api/v1/appointments/:id/confirm
      def confirm
        require_role('staff', 'salon_owner', 'admin')
        return if performed?
        return render_error('Only pending appointments can be confirmed', :unprocessable_entity) unless @appointment.pending?

        @appointment.update!(status: 'confirmed')
        NotifyBookingJob.perform_later(@appointment.id, 'confirmed')
        render json: { message: 'Appointment confirmed', appointment: serialize(@appointment) }
      end

      # PATCH /api/v1/appointments/:id/cancel
      def cancel
        unless @appointment.cancellable?
          return render_error('Appointment cannot be cancelled at this stage', :unprocessable_entity)
        end

        # Only the customer, staff, or admin can cancel
        unless [@appointment.customer_id, @appointment.staff_id].include?(current_user_id) || current_user_role == 'admin'
          return render_error('Forbidden', :forbidden)
        end

        @appointment.update!(status: 'cancelled')
        # Re-open the time slot
        TimeSlot.find_by(
          salon_id:   @appointment.salon_id,
          staff_id:   @appointment.staff_id,
          start_time: @appointment.scheduled_at
        )&.update!(available: true)

        NotifyBookingJob.perform_later(@appointment.id, 'cancelled')
        render json: { message: 'Appointment cancelled', appointment: serialize(@appointment) }
      end

      # PATCH /api/v1/appointments/:id/complete
      def complete
        require_role('staff', 'salon_owner', 'admin')
        return if performed?
        return render_error('Only confirmed appointments can be completed', :unprocessable_entity) unless @appointment.confirmed?

        @appointment.update!(status: 'completed')
        NotifyBookingJob.perform_later(@appointment.id, 'completed')
        render json: { message: 'Appointment completed', appointment: serialize(@appointment) }
      end

      private

      def set_appointment
        @appointment = Appointment.find_by(id: params[:id])
        render_error('Appointment not found', :not_found) unless @appointment
      end

      def appointment_params
        params.permit(:salon_id, :service_id, :staff_id, :scheduled_at, :notes)
      end

      def serialize(appointment)
        {
          id: appointment.id,
          customer_id: appointment.customer_id,
          salon_id: appointment.salon_id,
          service_id: appointment.service_id,
          staff_id: appointment.staff_id,
          scheduled_at: appointment.scheduled_at,
          status: appointment.status,
          notes: appointment.notes,
          created_at: appointment.created_at
        }
      end
    end
  end
end
