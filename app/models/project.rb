class Project < ApplicationRecord
  include LiveRefresh

  enum :status, { not_started: 0, in_progress: 1, review: 2, completed: 3, on_hold: 4 }

  belongs_to :created_by, class_name: "User", optional: true
  has_many :project_teams, dependent: :destroy
  has_many :teams, through: :project_teams
  has_many :tasks, dependent: :destroy
  has_many :documents, class_name: "ProjectDocument", dependent: :destroy, inverse_of: :project
  has_many :project_servers, dependent: :destroy
  has_many :servers, through: :project_servers

  before_validation { self.name = name.to_s.strip }

  validates :name, presence: true, length: { maximum: 100 },
                   uniqueness: { case_sensitive: false }
  validate :due_date_not_before_start_date

  scope :active,   -> { where(archived_at: nil) }
  scope :archived, -> { where.not(archived_at: nil) }
  scope :overdue,  -> { active.where.not(status: :completed).where("due_date < ?", Date.current) }

  def archived?  = archived_at.present?
  def archive!   = update!(archived_at: Time.current)
  def unarchive! = update!(archived_at: nil)

  def days_until_due
    due_date && (due_date - Date.current).to_i
  end

  def overdue?
    !archived? && !completed? && due_date.present? && due_date < Date.current
  end

  private

  def due_date_not_before_start_date
    return if start_date.blank? || due_date.blank?
    errors.add(:due_date, "can't be before the start date") if due_date < start_date
  end
end
