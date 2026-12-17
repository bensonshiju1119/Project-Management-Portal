class Team < ApplicationRecord
  belongs_to :parent, class_name: "Team", optional: true
  has_many :children, class_name: "Team", foreign_key: :parent_id,
                      inverse_of: :parent, dependent: :restrict_with_error
  has_many :team_memberships, dependent: :destroy
  has_many :users, through: :team_memberships
  has_many :project_teams, dependent: :destroy
  has_many :projects, through: :project_teams
  has_many :tasks, dependent: :restrict_with_error

  validates :name, presence: true, length: { maximum: 80 },
                   uniqueness: { scope: :parent_id, case_sensitive: false }

  scope :top_level, -> { where(parent_id: nil) }

  def leads      = users.team_lead
  def developers = users.developer

  def full_name
    parent ? "#{parent.name} › #{name}" : name
  end
end
