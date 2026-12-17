class MembershipPolicy < ApplicationPolicy
  def create?
    user.admin_of?(record.organization)
  end

  def update?
    create?
  end

  def destroy?
    create?
  end
end