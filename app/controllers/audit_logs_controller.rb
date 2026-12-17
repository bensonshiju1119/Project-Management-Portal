class AuditLogsController < ApplicationController
  def index
    authorize AuditLog
    @audit_logs = policy_scope(AuditLog).includes(:user)
                                        .order(created_at: :desc)
                                        .limit(100)
  end
end
