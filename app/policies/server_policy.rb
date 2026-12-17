class ServerPolicy < ApplicationPolicy
  def show?
    user.member_of?(organization)
  end

  def create?
    can_operate?
  end

  def start?
    can_operate?
  end

  def stop?
    can_operate?
  end

  def destroy?
    user.admin_of?(organization)
  end

  class Scope < Scope
    def resolve
      if user.super_admin?
        scope.all
      else
        scope.joins(:project).where(projects: { organization_id: user.organization_ids })
      end
    end
  end

  private

  def organization
    record.project.organization
  end

  def can_operate?
    user.super_admin? || %w[developer org_admin].include?(user.role_in(organization))
  end
end
