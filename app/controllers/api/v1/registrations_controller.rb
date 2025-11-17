module Api
  module V1
    class RegistrationsController < ApplicationController
      skip_before_action :verify_authenticity_token

      def create
        Rails.logger.info "RAW PARAMS: #{params.to_unsafe_h.inspect}"

        user = User.new(sign_up_params)

        if user.save
          render json: {
            message: "User created successfully",
            user: {
              id: user.id,
              email: user.email
            }
          }, status: :created
        else
          render json: {
            errors: user.errors.full_messages
          }, status: :unprocessable_entity
        end
      end

      private

      def sign_up_params
        Rails.logger.debug "CONTENT-TYPE: #{request.content_type}"
        Rails.logger.debug "RAW PARAMS (before extraction): #{params.to_unsafe_h.inspect}"

        # Prefer nested user hash when present and ensure it's an ActionController::Parameters
        container =
          if params[:user].is_a?(ActionController::Parameters)
            params.require(:user)
          else
            # Filter out controller/action/format keys when top-level params are used
            params
          end

        permitted = container.permit(:email, :password, :password_confirmation)
        Rails.logger.debug "SIGN UP PARAMS (permitted): #{permitted.to_h.inspect}"
        permitted
      end
    end
  end
end
