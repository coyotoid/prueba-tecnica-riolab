class HomeController < ApplicationController
  allow_unauthenticated_access only: :index

  def index
    if authenticated?
      if Current.user&.admin?
        redirect_to admin_root_path
      elsif Current.user&.player?
        redirect_to player_root_path
      end
    end
  end
end
