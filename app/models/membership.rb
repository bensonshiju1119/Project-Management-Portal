class Membership < ApplicationRecord
  belongs_to :user
  belongs_to :organization

  enum :role, { viewer: 0, developer: 1, billing: 2, org_admin: 3 }

  validates :user_id, uniqueness: { scope: :organization_id }
  validate :keep_one_admin, on: :update
  before_destroy :keep_one_admin_on_destroy, unless: :destroyed_by_association

  private

  def last_admin?
    role_was == "org_admin" &&
      organization.memberships.org_admin.where.not(id: id).none?
  end

  def keep_one_admin
    if role_changed? && last_admin?
      errors.add(:base, "An organization must keep at least one admin")
    end
  end

  def keep_one_admin_on_destroy
    if last_admin?
      errors.add(:base, "An organization must keep at least one admin")
      throw :abort
    end
  end
end