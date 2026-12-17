class TeamsController < ApplicationController
  def index
    @teams = policy_scope(Team).top_level
                               .includes(:users, children: :users)
                               .order(:name)
  end

  def show
    @team = policy_scope(Team).includes(:parent, :users, children: :users).find(params[:id])
    authorize @team
  end
end
