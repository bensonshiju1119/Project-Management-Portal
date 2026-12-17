class ApplicationController < ActionController::Base
  include Pundit::Authorization

  before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?

  after_action :verify_authorized,    except: :index, unless: :skip_pundit?
  after_action :verify_policy_scoped, only: :index,    unless: :skip_pundit?

  rescue_from Pundit::NotAuthorizedError do
    redirect_back fallback_location: root_path,
                  alert: "You are not allowed to do that."
  end

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:name])
    devise_parameter_sanitizer.permit(:account_update, keys: [:name])
  end

  private

    def skip_pundit?
    devise_controller? || controller_name.in?(%w[pages dashboard])
  end

  def audit!(action, resource, organization:, metadata: {})
    AuditLog.record(action: action, resource: resource, organization: organization,
                    user: current_user, metadata: metadata)
  end
end
