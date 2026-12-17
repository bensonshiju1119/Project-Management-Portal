class ProgressUpdate < ApplicationRecord
  belongs_to :task
  belongs_to :user

  validates :note, length: { maximum: 2000 }
  validates :note, presence: { message: "can't be blank unless the status changes" },
                   unless: :status_change?

  def status_change?
    from_status.present? && to_status.present? && from_status != to_status
  end
end
