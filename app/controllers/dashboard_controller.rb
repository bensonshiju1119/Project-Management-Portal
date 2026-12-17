class DashboardController < ApplicationController
  def index
    @active_projects  = policy_scope(Project).active.count
    @overdue_projects = policy_scope(Project).overdue.count
    @teams_count      = Team.count
    @members_count    = User.count
    @my_teams         = current_user.teams.includes(:parent).order(:name)
  end
end
