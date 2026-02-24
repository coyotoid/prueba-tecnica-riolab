module Api
  module V1
    class SessionsController < ActionController::API
      def create
        user = User.authenticate_by(
          email_address: params[:email],
          password: params[:password]
        )

        if user
          token = user.generate_api_token
          render json: {
            token: token,
            user: { id: user.id, email: user.email_address, role: user.role }
          }
        else
          render json: { error: "Invalid credentials" }, status: :unauthorized
        end
      end

      def destroy
        token = request.headers["Authorization"]&.remove("Bearer ")
        user = User.find_by(api_token: token)
        user&.invalidate_api_token
        render json: { message: "Logged out" }
      end
    end
  end
end
