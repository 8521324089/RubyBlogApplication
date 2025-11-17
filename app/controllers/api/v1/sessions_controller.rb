class Api::V1::SessionsController < Api::V1::BaseController
  # Devise helpers are available because we inherit from ApplicationController

  def create
    email    = params.dig(:session, :email)    || params[:email]
    password = params.dig(:session, :password) || params[:password]

    user = User.find_by(email: email)

    if user&.valid_password?(password)
      sign_in(user)
      render json: { message: "Logged in", user_id: user.id }, status: :ok
    else
      render json: { error: "Invalid email or password" }, status: :unauthorized
    end
  end

  def destroy
    sign_out(current_user) if current_user
    render json: { message: "Logged out" }, status: :ok
  end
end
