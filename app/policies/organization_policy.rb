class OrganizationPolicy < ApplicationPolicy
  def create?
    true # any logged-in user may start an organization
  end

  def show?
    user.member_of?(record)
  end

  def manage_members?
    user.admin_of?(record)
  end

  class Scope < Scope
    def resolve
      if user.super_admin?
        scope.all
      else
        scope.joins(:memberships).where(memberships: { user_id: user.id })
      end
    end
  end
end