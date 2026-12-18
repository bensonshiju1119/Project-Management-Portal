# Decides who gets which email, records each one in the log and queues it.
# Every public method is safe to call from a controller: it never raises,
# so a mail problem can never stop a task or project from being saved.
class Notifier
  class << self
    def task_assigned(task, actor:)
      recipients = task.assignee ? [task.assignee] : task.team.users.to_a

      safely do
        deliver(kind: :assignment, recipients: recipients, actor: actor,
                project: task.project, task: task,
                subject: "[#{task.project.name}] New task: #{task.title}",
                data: { "scope" => "task" })
      end
    end

    def task_status_changed(task, from:, to:, actor:, note: nil)
      recipients = [task.created_by, task.assignee, *leads_for(task.team)]

      safely do
        deliver(kind: :status_update, recipients: recipients, actor: actor,
                project: task.project, task: task,
                subject: "[#{task.project.name}] #{task.title}: #{to.humanize}",
                data: { "scope" => "task", "from" => from, "to" => to, "note" => note.presence })
      end
    end

    def project_status_changed(project, from:, to:, actor:)
      recipients = [project.created_by, *project.teams.flat_map { |team| leads_for(team) }]

      safely do
        deliver(kind: :status_update, recipients: recipients, actor: actor, project: project,
                subject: "[#{project.name}] Project status: #{to.humanize}",
                data: { "scope" => "project", "from" => from, "to" => to })
      end
    end

    def task_deadline(task, days:, recipients:)
      safely do
        deliver(kind: :deadline_reminder, recipients: recipients, actor: nil,
                project: task.project, task: task,
                subject: "[#{task.project.name}] Task due #{due_phrase(days)}: #{task.title}",
                data: { "scope" => "task", "days" => days },
                dedupe_key: "deadline:task:#{task.id}:#{task.due_date}:#{days}")
      end
    end

    def project_deadline(project, days:, recipients:)
      safely do
        deliver(kind: :deadline_reminder, recipients: recipients, actor: nil, project: project,
                subject: "Project due #{due_phrase(days)}: #{project.name}",
                data: { "scope" => "project", "days" => days },
                dedupe_key: "deadline:project:#{project.id}:#{project.due_date}:#{days}")
      end
    end

    # A manager's own message. The sender may be one of the recipients.
    def manual(recipients, subject:, message:, actor:, project: nil)
      safely do
        deliver(kind: :manual, recipients: recipients, actor: actor, project: project,
                subject: subject, data: { "message" => message }, skip_actor: false)
      end
    end

    def leads_for(team)
      [*team.leads, *team.parent&.leads].uniq
    end

    # Hands a log row to Sidekiq. If that fails (for example Redis is down),
    # the row is marked failed so a manager can resend it.
    def enqueue(log)
      SendEmailJob.perform_later(log)
    rescue StandardError => e
      log.update!(status: :failed, error_message: "Could not queue the email: #{e.message}".truncate(500))
    end

    private

    def deliver(kind:, recipients:, actor:, subject:, project: nil, task: nil,
                data: {}, dedupe_key: nil, skip_actor: true)
      people = recipients.compact.uniq
      people = people.reject { |user| user.id == actor&.id } if skip_actor

      people.filter_map do |user|
        log = EmailLog.create!(kind: kind, recipient: user, recipient_email: user.email,
                               sent_by: actor, project: project, task: task,
                               subject: subject.to_s.truncate(200), data: data,
                               dedupe_key: dedupe_key)
        enqueue(log)
        log
      rescue ActiveRecord::RecordNotUnique
        nil # this reminder was already sent to this person
      end
    end

    def due_phrase(days)
      case days
      when 0 then "today"
      when 1 then "tomorrow"
      else "in #{days} days"
      end
    end

    def safely
      yield
    rescue StandardError => e
      Rails.logger.error("Notification skipped: #{e.class}: #{e.message}")
      []
    end
  end
end
