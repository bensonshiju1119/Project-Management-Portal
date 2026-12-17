class AuditLog < ApplicationRecord
  belongs_to :user, optional: true
  belongs_to :organization

  validates :action, presence: true

  # Append-only: once saved, a log row can never be changed
  def readonly?
    !new_record?
  end

  def self.record(action:, resource:, organization:, user: nil, metadata: {})
    create!(
      action: action,
      resource_type: resource.class.name,
      resource_id: resource.id,
      organization: organization,
      user: user,
      metadata: metadata
    )
  end
end
