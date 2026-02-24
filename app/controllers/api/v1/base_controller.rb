module Api
  module V1
    class BaseController < ActionController::API
      before_action :authenticate_api_user!

      private

      def authenticate_api_user!
        token = request.headers["Authorization"]&.remove("Bearer ")
        @current_api_user = User.find_by(api_token: token) if token.present?
        render json: { error: "Unauthorized" }, status: :unauthorized unless @current_api_user
      end

      def current_api_user
        @current_api_user
      end

      def require_admin!
        render json: { error: "Forbidden" }, status: :forbidden unless current_api_user.admin?
      end

      def require_player!
        render json: { error: "Forbidden" }, status: :forbidden unless current_api_user.player?
      end
    end
  end
end
