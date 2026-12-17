class DashboardController < ApplicationController
  def index
    projects = policy_scope(Project)
    tasks    = policy_scope(Task).in_active_projects

    @active_projects  = projects.active.count
    @overdue_projects = projects.overdue.count
    @open_tasks       = tasks.unfinished.count
    @overdue_tasks    = tasks.overdue.count
    @teams_count      = Team.count
    @members_count    = User.count
    @my_teams         = current_user.teams.includes(:parent).order(:name)
    @my_tasks         = tasks.unfinished.where(assignee_id: current_user.id)
                             .includes(:project)
                             .order(Arel.sql("tasks.due_date ASC NULLS LAST"), priority: :desc)
                             .limit(5)
    @due_soon = DeadlineFeed.new(current_user).items(to: Date.current + 7).first(8)                                
  end
end
