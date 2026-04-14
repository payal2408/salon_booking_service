class Appointment < ApplicationRecord
  STATUSES = %w[pending confirmed completed cancelled no_show].freeze

  validates :customer_id,  presence: true
  validates :salon_id,     presence: true
  validates :service_id,   presence: true
  validates :staff_id,     presence: true
  validates :scheduled_at, presence: true
  validates :status,       inclusion: { in: STATUSES }
  validate  :scheduled_at_must_be_future, on: :create

  scope :by_status,   ->(s) { where(status: s) }
  scope :upcoming,    -> { where('scheduled_at > ?', Time.current).where(status: %w[pending confirmed]) }
  scope :for_customer, ->(id) { where(customer_id: id) }

  STATUSES.each do |s|
    define_method("#{s}?") { status == s }
  end

  def cancellable?
    %w[pending confirmed].include?(status)
  end

  private

  def scheduled_at_must_be_future
    return unless scheduled_at.present?

    errors.add(:scheduled_at, 'must be in the future') if scheduled_at <= Time.current
  end
end
