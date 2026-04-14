Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      resources :appointments do
        member do
          patch :confirm
          patch :cancel
          patch :complete
        end
      end

      resources :time_slots, only: [:index, :create, :destroy] do
        collection do
          post :generate   # bulk-generate slots for a salon/staff/date range
        end
      end
    end
  end

  get '/health', to: proc { [200, {}, [{ status: 'ok', service: 'booking_service' }.to_json]] }
end
