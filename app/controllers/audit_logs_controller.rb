class AuditLogsController < ApplicationController
  def index
    @organization = policy_scope(Organization).find(params[:organization_id])
    authorize AuditLog.new(organization: @organization)

    @audit_logs = policy_scope(AuditLog)
                    .where(organization: @organization)
                    .includes(:user)
                    .order(created_at: :desc)
                    .limit(100)
  end
end
