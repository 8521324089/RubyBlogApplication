module Api
  module V1
    class UsersController < ApplicationController
      before_action :authenticate_user!
      skip_before_action :verify_authenticity_token

      # DELETE /api/v1/delete_account
      def destroy
        user = current_user

        if user.destroy
          sign_out(user)

          render json: {
            message: "User account deleted successfully"
          }, status: :ok
        else
          render json: {
            errors: user.errors.full_messages
          }, status: :unprocessable_entity
        end
      end
    end
  end
end
