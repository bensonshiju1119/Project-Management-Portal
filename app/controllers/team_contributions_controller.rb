class TeamContributionsController < ApplicationController
  def index
    authorize :team_stats, :index?
    skip_policy_scope # TeamStats applies the Project scope itself

    @project_id      = params[:project_id].presence&.to_i
    stats            = TeamStats.new(current_user, project_id: @project_id)
    @blocks          = stats.blocks
    @summary         = stats.team_summary
    @project_options = stats.project_options
  end
end
