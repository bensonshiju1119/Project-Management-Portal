class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  enum :role, { developer: 0, team_lead: 1, project_manager: 2, super_admin: 3 }

  has_many :team_memberships, dependent: :destroy
  has_many :teams, through: :team_memberships
  has_many :created_projects, class_name: "Project", foreign_key: :created_by_id,
                              inverse_of: :created_by, dependent: :nullify

  validate :only_one_super_admin

  def display_name = name.presence || email

  # Project Managers and the Super Admin manage projects
  def manager? = super_admin? || project_manager?

  # Teams whose projects this user may see. A team lead also sees
  # projects of the sub-groups of their teams.
  def visible_team_ids
    ids = team_ids
    ids += Team.where(parent_id: ids).pluck(:id) if team_lead?
    ids.uniq
  end

  private

  def only_one_super_admin
    return unless super_admin?

    if User.super_admin.where.not(id: id).exists?
      errors.add(:role, "Super Admin already exists. Only one is allowed.")
    end
  end
end
