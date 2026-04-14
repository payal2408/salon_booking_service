class TimeSlot < ApplicationRecord
  validates :salon_id,   presence: true
  validates :staff_id,   presence: true
  validates :start_time, presence: true
  validates :end_time,   presence: true
  validate  :end_time_after_start_time

  scope :available,   -> { where(available: true) }
  scope :for_salon,   ->(id) { where(salon_id: id) }
  scope :for_staff,   ->(id) { where(staff_id: id) }
  scope :on_date,     ->(date) { where('start_time::date = ?', date) }

  private

  def end_time_after_start_time
    return unless start_time.present? && end_time.present?

    errors.add(:end_time, 'must be after start time') if end_time <= start_time
  end
end
