class EmailLog < ApplicationRecord
  # Which mailer method sends each kind of email
  MAILER_ACTIONS = {
    "assignment"        => :task_assigned,
    "status_update"     => :status_changed,
    "deadline_reminder" => :deadline_reminder,
    "manual"            => :manual_message
  }.freeze

  enum :kind,   { assignment: 0, status_update: 1, deadline_reminder: 2, manual: 3 }
  enum :status, { queued: 0, sent: 1, failed: 2 }

  belongs_to :recipient, class_name: "User", optional: true
  belongs_to :sent_by,   class_name: "User", optional: true
  belongs_to :project, optional: true
  belongs_to :task, optional: true

  validates :recipient_email, presence: true
  validates :subject, presence: true

  # True when the task or project this email is about no longer exists
  def source_missing?
    return false if manual?

    data["scope"] == "project" ? project.nil? : task.nil?
  end
end
