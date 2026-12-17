class AuditLog < ApplicationRecord
  belongs_to :user, optional: true

  validates :action, presence: true

  # Append-only: once saved, a log row can never be changed
  def readonly?
    !new_record?
  end

  def self.record(action:, resource:, user: nil, metadata: {})
    create!(
      action: action,
      resource_type: resource.class.name,
      resource_id: resource.id,
      user: user,
      metadata: metadata
    )
  end
end
