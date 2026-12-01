class ApplicationController < ActionController::Base
  allow_browser versions: :modern
  before_action :permit_admin_username, if: :devise_controller?

  def after_sign_in_path_for(resource)
    resource.is_a?(AdminUser) ? admin_produtos_path : super
  end

  def after_sign_out_path_for(resource_or_scope)
    resource_or_scope == :admin_user ? new_admin_user_session_path : super
  end

  private def current_car
    @current_car ||= Car.find_by(id: session[:car_id]) || 
      Car.create.tap { |c| session[:car_id] = c.id }
  end

  def permit_admin_username
    devise_parameter_sanitizer.permit(:sign_up, keys: [:username])
  end

  helper_method :current_car

end
