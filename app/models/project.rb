class Project < ApplicationRecord
  belongs_to :organization
  has_many :servers, dependent: :destroy

  validates :name, presence: true, length: { maximum: 60 },
                   uniqueness: { scope: :organization_id }
end