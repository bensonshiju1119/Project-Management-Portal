class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :memberships, dependent: :destroy
  has_many :organizations, through: :memberships


  def role_in(organization)
    memberships.find_by(organization_id: organization.id)&.role 
  end 

  def member_of?(organization)
    super_admin? || role_in(organization).present?
  end 

  def admin_of?(organization)
    super_admin? || role_in(organization) == "org_admin"
  end 
end
