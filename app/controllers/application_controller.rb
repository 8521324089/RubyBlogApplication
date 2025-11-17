class ApplicationController < ActionController::Base
  protect_from_forgery with: :exception

  # 🔓 Allow Devise requests (like POST /users) without CSRF token
  skip_before_action :verify_authenticity_token, if: :devise_controller?
end
