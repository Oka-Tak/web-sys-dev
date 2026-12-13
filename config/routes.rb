Rails.application.routes.draw do
  root "pages#login"
  get "pages/admin-detail", to: "pages#admin_detail"
  get "pages/admin-mypage", to: "pages#admin_mypage"
  get "pages/cart"
  post "pages/cart", to: "pages#cart_submit"
  get "pages/detail"
  post "pages/detail", to: "pages#detail_submit"
  get "pages/edit-info", to: "pages#edit_info"
  get "pages/history"
  post "pages/history", to: "pages#history_submit"
  get "pages/index"
  get "pages/login"
  get "pages/mypage"
  post "pages/mypage", to: "pages#mypage_submit"
  get "pages/pickup-store", to: "pages#pickup_store"
  get "pages/results"
  get "pages/review"
  get "pages/search"
  get "pages/sign-up"
  get "pages/store-statistics-detail", to: "pages#store_statistics_detail"
  get "pages/store-statistics", to: "pages#store_statistics"
  get "pages/user-statistics", to: "pages#user_statistics"
  post "pages/login-admincheck", to: "pages#login_admincheck"
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
