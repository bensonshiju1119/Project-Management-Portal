class ProjectsController < ApplicationController
  before_action :set_project,  only: %i[show edit update archive unarchive]
  before_action :load_options, only: %i[new create edit update]

  def index
    @filter = params[:filter] == "archived" ? "archived" : "active"
    @status = Project.statuses.key?(params[:status]) ? params[:status] : nil

    @projects = policy_scope(Project).includes(:teams)
    @projects = @filter == "archived" ? @projects.archived : @projects.active
    @projects = @projects.where(status: @status) if @status
    @projects = @projects.order(:due_date, :name)
  end

  def show
    @tasks = policy_scope(Task).where(project_id: @project.id)
                               .includes(:team, :assignee)
                               .order(Arel.sql("tasks.due_date ASC NULLS LAST"), priority: :desc)
    @documents = policy_scope(ProjectDocument).where(project_id: @project.id)
                                              .includes(:uploaded_by).with_attached_file
                                              .order(created_at: :desc)
    @servers = @project.servers.order(:environment, :name)
  end

  def new
    @project = Project.new
    authorize @project
  end

  def create
    @project = Project.new(project_params)
    @project.created_by = current_user
    authorize @project

    if @project.save
      audit!("project.created", @project,
             metadata: { name: @project.name,
                         teams: @project.teams.map(&:name).sort.join(", "),
                         servers: @project.servers.map(&:name).sort.join(", ") })
      redirect_to @project, notice: "Project created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    old_team_ids   = @project.team_ids.sort
    old_server_ids = @project.server_ids.sort

    if @project.update(project_params)
      changed = @project.saved_changes.keys - %w[updated_at]
      changed << "teams"   if @project.team_ids.sort   != old_team_ids
      changed << "servers" if @project.server_ids.sort != old_server_ids
      audit!("project.updated", @project,
             metadata: { name: @project.name, changed: changed.join(", ") })
          if @project.saved_change_to_status?
        Notifier.project_status_changed(@project, from: @project.status_before_last_save,
                                                  to: @project.status, actor: current_user)
      end
      redirect_to @project, notice: "Project updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def archive
    @project.archive!
    audit!("project.archived", @project, metadata: { name: @project.name })
    redirect_to projects_path, notice: "#{@project.name} was archived."
  end

  def unarchive
    @project.unarchive!
    audit!("project.unarchived", @project, metadata: { name: @project.name })
    redirect_to @project, notice: "#{@project.name} was restored."
  end

  private

  def set_project
    @project = policy_scope(Project).find(params[:id])
    authorize @project
  end

  def load_options
    @teams_tree     = Team.top_level.includes(:children).order(:name)
    @server_options = Server.order(:environment, :name)
  end

  def project_params
    params.require(:project).permit(:name, :description, :start_date, :due_date,
                                    :status, team_ids: [], server_ids: [])
  end
end
