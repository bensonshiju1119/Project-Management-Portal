class Organization < ApplicationRecord
  has_many :memberships, dependent: :destroy
  has_many :users, through: :memberships
  has_many :projects, dependent: :destroy
  has_many :audit_logs, dependent: :delete_all
  validates :name, presence: true, length: { maximum: 80 }
  PLANS = %w[free pro enterprise].freeze
  validates :plan, inclusion: { in: PLANS }
end
