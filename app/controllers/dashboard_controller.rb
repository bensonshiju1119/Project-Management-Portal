class DashboardController < ApplicationController
  def index
    @teams_count   = Team.count
    @members_count = User.count
    @my_teams      = current_user.teams.includes(:parent).order(:name)
  end
end
