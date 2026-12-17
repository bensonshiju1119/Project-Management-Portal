class ProjectPolicy < ApplicationPolicy
  def show?
    user.member_of?(record.organization)
  end

  def create?
    user.admin_of?(record.organization)
  end

  def destroy?
    create?
  end

  class Scope < Scope
    def resolve
      if user.super_admin?
        scope.all
      else
        scope.where(organization_id: user.organization_ids)
      end
    end
  end
end
