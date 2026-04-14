class CreateAppointments < ActiveRecord::Migration[7.1]
  def change
    create_table :appointments do |t|
      t.bigint  :customer_id,  null: false   # user_service user id
      t.bigint  :salon_id,     null: false   # salon_service salon id
      t.bigint  :service_id,   null: false   # salon_service service id
      t.bigint  :staff_id,     null: false   # salon_service staff_member user_id
      t.datetime :scheduled_at, null: false
      t.string   :status,      null: false, default: 'pending'
      t.text     :notes

      t.timestamps
    end

    add_index :appointments, :customer_id
    add_index :appointments, :salon_id
    add_index :appointments, :staff_id
    add_index :appointments, :status
    add_index :appointments, :scheduled_at
  end
end
