class NotificationMailer < ApplicationMailer
  def task_assigned(log)
    task = log.task
    target = task.assignee ? "a task to you" : "a task to your team"

    build_notification(log,
      heading:   "You have a new assignment",
      intro:     "#{actor_name(log)} assigned #{target}.",
      details:   task_details(task),
      link_url:  task_url(task), link_text: "Open the task")
  end

  def status_changed(log)
    from = log.data["from"].to_s.humanize
    to   = log.data["to"].to_s.humanize

    if log.data["scope"] == "project"
      project = log.project
      build_notification(log,
        heading:   "Project status updated",
        intro:     "#{actor_name(log)} changed the status of #{project.name} from #{from} to #{to}.",
        details:   project_details(project),
        link_url:  project_url(project), link_text: "Open the project")
    else
      task = log.task
      build_notification(log,
        heading:   "Task status updated",
        intro:     "#{actor_name(log)} changed the status of \"#{task.title}\" from #{from} to #{to}.",
        details:   task_details(task),
        note:      log.data["note"],
        link_url:  task_url(task), link_text: "Open the task")
    end
  end

  def deadline_reminder(log)
    days = log.data["days"].to_i
    when_text = case days
                when 0 then "is due today"
                when 1 then "is due tomorrow"
                else "is due in #{days} days"
                end

    if log.data["scope"] == "project"
      project = log.project
      build_notification(log,
        heading:   "Deadline reminder",
        intro:     "The project #{project.name} #{when_text}.",
        details:   project_details(project),
        link_url:  project_url(project), link_text: "Open the project")
    else
      task = log.task
      build_notification(log,
        heading:   "Deadline reminder",
        intro:     "The task \"#{task.title}\" #{when_text}.",
        details:   task_details(task),
        link_url:  task_url(task), link_text: "Open the task")
    end
  end

  def manual_message(log)
    project = log.project
    about   = project ? " about #{project.name}" : ""

    build_notification(log,
      heading:   log.subject,
      intro:     "#{actor_name(log)} sent you a message#{about}.",
      note:      log.data["message"],
      link_url:  (project_url(project) if project), link_text: "Open the project")
  end

  private

  def build_notification(log, heading:, intro:, details: [], note: nil, link_url: nil, link_text: nil)
    @heading   = heading
    @intro     = intro
    @details   = details
    @note      = note
    @link_url  = link_url
    @link_text = link_text

    mail(to: log.recipient_email, subject: log.subject, template_name: "notification")
  end

  def actor_name(log)
    log.sent_by&.display_name || "A teammate"
  end

  def task_details(task)
    [["Task", task.title],
     ["Project", task.project.name],
     ["Team", task.team.name],
     ["Assigned to", task.assignee&.display_name || "Whole team"],
     ["Priority", task.priority.humanize],
     ["Status", task.status.humanize],
     ["Due date", task.due_date ? task.due_date.strftime("%d %b %Y") : "Not set"]]
  end

  def project_details(project)
    [["Project", project.name],
     ["Status", project.status.humanize],
     ["Deadline", project.due_date ? project.due_date.strftime("%d %b %Y") : "Not set"],
     ["Teams", project.teams.map(&:name).sort.to_sentence.presence || "None yet"]]
  end
end
