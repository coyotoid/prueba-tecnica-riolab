module PlayerAuthorization
  extend ActiveSupport::Concern

  included do
    before_action :require_player
  end

  private
  def require_player
    redirect_to root_path, alert: "Not authorized" unless Current.user&.player?
  end
end
