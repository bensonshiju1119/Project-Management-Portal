class Task < ApplicationRecord
  include LiveRefresh

  enum :status,   { not_started: 0, in_progress: 1, review: 2, completed: 3, on_hold: 4 }
  enum :priority, { low: 0, medium: 1, high: 2, urgent: 3 }

  belongs_to :project
  belongs_to :team
  belongs_to :assignee,   class_name: "User", optional: true
  belongs_to :created_by, class_name: "User", optional: true
  has_many :progress_updates, dependent: :destroy

  before_validation { self.title = title.to_s.strip }

  validates :title, presence: true, length: { maximum: 120 }
  validate :team_is_on_project,
           if: -> { project && team && (team_id_changed? || project_id_changed?) }
  validate :assignee_is_in_team,
           if: -> { assignee && team && (assignee_id_changed? || team_id_changed?) }

  before_save :track_completion, if: :status_changed?

  delegate :archived?, to: :project

  scope :unfinished,         -> { where.not(status: :completed) }
  scope :overdue,            -> { unfinished.where("tasks.due_date < ?", Date.current) }
  scope :in_active_projects, -> { joins(:project).where(projects: { archived_at: nil }) }

  def days_until_due
    due_date && (due_date - Date.current).to_i
  end

  def overdue?
    !completed? && !archived? && due_date.present? && due_date < Date.current
  end

  private

  def live_refresh_streams
    ["status", self, project]
  end

  def team_is_on_project
    unless project.team_ids.include?(team_id)
      errors.add(:team, "must be one of the project's assigned teams")
    end
  end

  def assignee_is_in_team
    unless team.users.exists?(assignee_id)
      errors.add(:assignee, "must be a member of #{team.name}")
    end
  end

  def track_completion
    self.completed_at = completed? ? Time.current : nil
  end
end
