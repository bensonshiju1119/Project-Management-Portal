class StatusController < ApplicationController
  def index
    base  = policy_scope(Project).active
    tasks = policy_scope(Task).in_active_projects.to_a

    @projects         = base.includes(:teams).order(:due_date, :name)
    @project_counts   = base.group(:status).count
    @task_counts      = Task.statuses.keys.index_with { |s| tasks.count { |t| t.status == s } }
    @tasks_by_project = tasks.group_by(&:project_id)
  end
end