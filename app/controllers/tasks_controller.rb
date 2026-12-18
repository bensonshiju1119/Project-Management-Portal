class TasksController < ApplicationController
  before_action :set_project, only: %i[new create]
  before_action :set_task,    only: %i[show edit update destroy]

  def index
    @view     = %w[all mine team].include?(params[:view]) ? params[:view] : "all"
    @status   = params[:status].presence
    @priority = Task.priorities.key?(params[:priority]) ? params[:priority] : nil

    tasks = policy_scope(Task).in_active_projects.includes(:project, :team, :assignee)
    tasks = tasks.where(assignee_id: current_user.id)           if @view == "mine"
    tasks = tasks.where(team_id: current_user.visible_team_ids) if @view == "team"

    tasks = if @status == "all"
              tasks
            elsif Task.statuses.key?(@status)
              tasks.where(status: @status)
            else
              tasks.unfinished
            end
    tasks = tasks.where(priority: @priority) if @priority

    @tasks = tasks.order(Arel.sql("tasks.due_date ASC NULLS LAST"), priority: :desc, title: :asc)
  end

  def show
    authorize @task
    @updates = @task.progress_updates.includes(:user).order(created_at: :desc)
  end

  def new
    @task = @project.tasks.new
    authorize @task
    load_options(@project)
  end

  def create
    @task = @project.tasks.new(task_params)
    @task.created_by = current_user
    authorize @task

    if @task.save
      audit!("task.created", @task, metadata: audit_data(@task))
            Notifier.task_assigned(@task, actor: current_user)
      redirect_to @task, notice: "Task created."
    else
      load_options(@project)
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @task
    load_options(@task.project)
  end

  def update
    authorize @task                       # may they edit this task at all?
    @task.assign_attributes(task_params)
    authorize @task                       # may they save it like this? (e.g. moved to another team)
    changed = @task.changed - %w[updated_at]

    if @task.save
      audit!("task.updated", @task,
             metadata: audit_data(@task).merge(changed: changed.join(", ")))
            if @task.saved_change_to_assignee_id? || @task.saved_change_to_team_id?
        Notifier.task_assigned(@task, actor: current_user)
      end
      redirect_to @task, notice: "Task updated."
    else
      load_options(@task.project)
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @task
    @task.destroy
    audit!("task.deleted", @task, metadata: audit_data(@task))
    redirect_to project_path(@task.project), notice: "Task deleted."
  end

  private

  def set_project
    @project = policy_scope(Project).find(params[:project_id])
  end

  def set_task
    @task = policy_scope(Task).find(params[:id])
  end

  # Managers choose from every team on the project; leads only from their own
  def load_options(project)
    teams = project.teams.includes(:users).order(:name)
    teams = teams.where(id: current_user.visible_team_ids) unless current_user.manager?
    @team_options = teams
  end

  def task_params
    params.require(:task).permit(:title, :description, :priority, :due_date, :team_id, :assignee_id)
  end

  def audit_data(task)
    { title: task.title, project: task.project.name, team: task.team.name,
      assignee: task.assignee&.email || "whole team" }
  end
end
