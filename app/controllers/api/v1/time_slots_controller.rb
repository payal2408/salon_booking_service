module Api
  module V1
    class TimeSlotsController < ApplicationController
      skip_before_action :authenticate_request, only: [:index]

      # GET /api/v1/time_slots?salon_id=&staff_id=&date=
      def index
        return render_error('salon_id is required', :bad_request) unless params[:salon_id].present?

        slots = TimeSlot.where(salon_id: params[:salon_id], available: true)
        slots = slots.where(staff_id: params[:staff_id]) if params[:staff_id].present?
        slots = slots.where('start_time::date = ?', params[:date]) if params[:date].present?
        slots = slots.order(:start_time)

        render json: { time_slots: slots.map { |s| serialize_slot(s) } }
      end

      # POST /api/v1/time_slots/generate
      # Bulk-generate slots for a salon/staff member over a date range.
      def generate
        require_role('salon_owner', 'admin')
        return if performed?

        result = AvailabilityService.generate_slots(
          salon_id:         params[:salon_id],
          staff_id:         params[:staff_id],
          start_date:       Date.parse(params[:start_date]),
          end_date:         Date.parse(params[:end_date]),
          slot_duration_min: params[:slot_duration_min]&.to_i || 30,
          working_hours:    params[:working_hours] || { start: '09:00', end: '18:00' }
        )

        render json: { message: "#{result} slots generated" }, status: :created
      rescue ArgumentError => e
        render_error(e.message, :unprocessable_entity)
      end

      # DELETE /api/v1/time_slots/:id
      def destroy
        require_role('salon_owner', 'admin')
        return if performed?

        slot = TimeSlot.find_by(id: params[:id])
        return render_error('Slot not found', :not_found) unless slot
        return render_error('Cannot delete a booked slot', :unprocessable_entity) unless slot.available?

        slot.destroy!
        render json: { message: 'Time slot deleted' }
      end

      private

      def serialize_slot(slot)
        {
          id: slot.id,
          salon_id: slot.salon_id,
          staff_id: slot.staff_id,
          start_time: slot.start_time,
          end_time: slot.end_time,
          available: slot.available
        }
      end
    end
  end
end
