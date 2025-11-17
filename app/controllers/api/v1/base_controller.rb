# app/controllers/api/v1/base_controller.rb
module Api
  module V1
    class BaseController < ActionController::API
      include Devise::Controllers::Helpers

      private

      def ensure_logged_in
        unless current_user
          render json: { error: "Unauthorized" }, status: :unauthorized
        end
      end
    end
  end
end
