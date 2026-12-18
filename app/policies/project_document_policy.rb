class ProjectDocumentPolicy < ApplicationPolicy
  def index?    = true
  def show?     = project_visible?
  def download? = show?

  # new? works without a project (the global Upload button)
  def new?
    can_upload? && open_project?
  end

  def create?
    new? && record.project.present? && project_visible?
  end

  def edit?    = update?
  def destroy? = update?

  def update?
    open_project? && (user.manager? || (user.team_lead? && own_upload?))
  end

  class Scope < Scope
    def resolve
      return scope.all if user.manager?

      scope.where(project_id: Pundit.policy_scope!(user, Project).select(:id))
    end
  end

  private

  def can_upload?
    user.manager? || user.team_lead?
  end

  def open_project?
    record.project.nil? || !record.project.archived?
  end

  def project_visible?
    ProjectPolicy.new(user, record.project).show?
  end

  def own_upload?
    record.uploaded_by_id == user.id
  end
end
