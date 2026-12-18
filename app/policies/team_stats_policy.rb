class TeamStatsPolicy < ApplicationPolicy
  def index?
    user.manager? || user.team_lead?
  end
end
