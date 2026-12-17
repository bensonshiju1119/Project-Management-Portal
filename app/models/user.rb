class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  enum :role, { developer: 0, team_lead: 1, project_manager: 2, super_admin: 3 }

  has_many :memberships, dependent: :destroy
  has_many :organizations, through: :memberships
  has_many :team_memberships, dependent: :destroy
  has_many :teams, through: :team_memberships

  validate :only_one_super_admin

  def display_name = name.presence || email

  def role_in(organization)
    memberships.find_by(organization_id: organization.id)&.role
  end

  def member_of?(organization)
    super_admin? || role_in(organization).present?
  end

  def admin_of?(organization)
    super_admin? || role_in(organization) == "org_admin"
  end

  private

  def only_one_super_admin
    return unless super_admin?

    if User.super_admin.where.not(id: id).exists?
      errors.add(:role, "Super Admin already exists. Only one is allowed.")
    end
  end
end
