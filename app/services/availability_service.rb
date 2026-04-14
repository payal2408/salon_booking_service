class AvailabilityService
  # Generates time slots for a given salon/staff/date range.
  # Returns the count of slots created.
  def self.generate_slots(salon_id:, staff_id:, start_date:, end_date:, slot_duration_min: 30, working_hours: { start: '09:00', end: '18:00' })
    raise ArgumentError, 'end_date must be >= start_date' if end_date < start_date
    raise ArgumentError, 'slot_duration_min must be > 0' unless slot_duration_min.positive?

    work_start_h, work_start_m = working_hours[:start].split(':').map(&:to_i)
    work_end_h,   work_end_m   = working_hours[:end].split(':').map(&:to_i)

    created = 0

    (start_date..end_date).each do |date|
      current = Time.utc(date.year, date.month, date.day, work_start_h, work_start_m)
      day_end = Time.utc(date.year, date.month, date.day, work_end_h,   work_end_m)

      while current + slot_duration_min.minutes <= day_end
        slot_end = current + slot_duration_min.minutes

        # Skip if slot already exists
        unless TimeSlot.exists?(salon_id: salon_id, staff_id: staff_id, start_time: current)
          TimeSlot.create!(
            salon_id:  salon_id,
            staff_id:  staff_id,
            start_time: current,
            end_time:  slot_end,
            available: true
          )
          created += 1
        end

        current = slot_end
      end
    end

    created
  end
end
