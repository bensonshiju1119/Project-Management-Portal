# Queues reminder emails for tasks and projects due in 3 days, 1 day or today.
# Safe to run as often as you like: each reminder is only ever sent once.
class DeadlineReminderJob < ApplicationJob
  queue_as :default

  REMINDER_DAYS = [3, 1, 0].freeze

  def perform
    REMINDER_DAYS.each do |days|
      date = Date.current + days
      remind_tasks(date, days)
      remind_projects(date, days)
    end
  end

  private

  def remind_tasks(date, days)
    Task.unfinished.in_active_projects.where(due_date: date)
        .includes(:project, :team, :assignee).find_each do |task|
      recipients = task.assignee ? [task.assignee] : task.team.users.to_a
      Notifier.task_deadline(task, days: days, recipients: recipients)
    end
  end

  def remind_projects(date, days)
    Project.active.where.not(status: :completed).where(due_date: date)
           .includes(:created_by, :teams).find_each do |project|
      recipients = [project.created_by, *project.teams.flat_map { |team| Notifier.leads_for(team) }]
      Notifier.project_deadline(project, days: days, recipients: recipients)
    end
  end
end
