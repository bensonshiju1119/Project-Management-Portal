class ServerPolicy < ApplicationPolicy
  def index? = true

  def show?
    user.manager? || linked_to_visible_project?
  end

  # Only the Super Admin maintains the server inventory
  def new?     = user.super_admin?
  def create?  = user.super_admin?
  def edit?    = update?
  def update?  = user.super_admin?
  def destroy? = user.super_admin?

  class Scope < Scope
    def resolve
      return scope.all if user.manager?

      visible_projects = Pundit.policy_scope!(user, Project).active.select(:id)
      scope.where(id: ProjectServer.where(project_id: visible_projects).select(:server_id))
    end
  end

  private

  def linked_to_visible_project?
    Pundit.policy_scope!(user, Project).active
          .joins(:project_servers)
          .where(project_servers: { server_id: record.id })
          .exists?
  end
end
