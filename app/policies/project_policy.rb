class ProjectPolicy < ApplicationPolicy
  def index?     = true
  def show?      = user.manager? || (user.visible_team_ids & record.team_ids).any?
  def create?    = user.manager?
  def update?    = user.manager?
  def archive?   = user.manager?
  def unarchive? = user.manager?

  class Scope < Scope
    def resolve
      return scope.all if user.manager?

      scope.where(id: ProjectTeam.where(team_id: user.visible_team_ids).select(:project_id))
    end
  end
end
