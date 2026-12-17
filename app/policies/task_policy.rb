class TaskPolicy < ApplicationPolicy
  def index? = true
  def show?  = visible?

  def new?
    open_project? && (user.manager? || user.team_lead?)
  end

  # A lead may submit without a team: the model's validation then reports it
  def create?
    open_project? && (user.manager? || (user.team_lead? && (record.team_id.nil? || leads_team?)))
  end

  def edit?    = update?
  def update?  = open_project? && (user.manager? || leads_team?)
  def destroy? = update?

  # May this user post a progress update or change the status?
  def progress?
    open_project? && (user.manager? || leads_team? || assigned_to_user? || team_task_member?)
  end

  class Scope < Scope
    def resolve
      return scope.all if user.manager?

      scope.where(team_id: user.visible_team_ids).or(scope.where(assignee_id: user.id))
    end
  end

  private

  def visible?
    user.manager? || assigned_to_user? || user.visible_team_ids.include?(record.team_id)
  end

  def open_project?
    !record.project.archived?
  end

  def leads_team?
    user.team_lead? && user.visible_team_ids.include?(record.team_id)
  end

  def assigned_to_user?
    record.assignee_id == user.id
  end

  # A task with no individual assignee belongs to the whole team
  def team_task_member?
    record.assignee_id.nil? && user.team_ids.include?(record.team_id)
  end
end
