class AuditLogPolicy < ApplicationPolicy
  def index? = user.super_admin?

  class Scope < Scope
    def resolve
      user.super_admin? ? scope.all : scope.none
    end
  end
end
