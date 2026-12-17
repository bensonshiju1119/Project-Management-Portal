class AuditLogPolicy < ApplicationPolicy
  def index?
    user.admin_of?(record.organization)
  end

  class Scope < Scope
    def resolve
      if user.super_admin?
        scope.all
      else
        scope.where(organization_id: user.memberships.org_admin.select(:organization_id))
      end
    end
  end
end
