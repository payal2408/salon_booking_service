class CreateTimeSlots < ActiveRecord::Migration[7.1]
  def change
    create_table :time_slots do |t|
      t.bigint   :salon_id,  null: false
      t.bigint   :staff_id,  null: false
      t.datetime :start_time, null: false
      t.datetime :end_time,   null: false
      t.boolean  :available,  null: false, default: true

      t.timestamps
    end

    add_index :time_slots, [:salon_id, :staff_id, :start_time], unique: true, name: 'idx_time_slots_unique'
    add_index :time_slots, :available
  end
end
