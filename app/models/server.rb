class Server < ApplicationRecord
  REGIONS = %w[us-east eu-west ap-south].freeze
  SIZES = {
    "small"  => "1 vCPU / 2 GB",
    "medium" => "2 vCPU / 4 GB",
    "large"  => "4 vCPU / 8 GB"
  }.freeze
  TRANSITIONAL = %w[pending provisioning starting stopping].freeze

  belongs_to :project
  has_one :organization, through: :project

  enum :status, {
    stopped: 0, running: 1, pending: 2,
    provisioning: 3, starting: 4, stopping: 5, failed: 6
  }

  validates :name, presence: true, length: { maximum: 60 },
                   format: { with: /\A[a-z0-9-]+\z/,
                             message: "may only contain lowercase letters, numbers and hyphens" },
                   uniqueness: { scope: :project_id }
  validates :region, inclusion: { in: REGIONS }
  validates :size,   inclusion: { in: SIZES.keys }

  broadcasts_refreshes
  broadcasts_refreshes_to :project

  def transitioning? = TRANSITIONAL.include?(status)
  def can_start?     = stopped?
  def can_stop?      = running?
end
