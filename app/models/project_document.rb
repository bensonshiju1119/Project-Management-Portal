class ProjectDocument < ApplicationRecord
  MAX_FILE_SIZE = 25.megabytes

  ALLOWED_TYPES = %w[
    application/pdf
    application/msword
    application/vnd.openxmlformats-officedocument.wordprocessingml.document
    application/vnd.ms-excel
    application/vnd.openxmlformats-officedocument.spreadsheetml.sheet
    application/vnd.ms-powerpoint
    application/vnd.openxmlformats-officedocument.presentationml.presentation
    application/zip
    application/json
    image/png
    image/jpeg
    image/gif
    text/plain
    text/csv
    text/markdown
  ].freeze

  enum :category, { requirements: 0, design: 1, technical: 2, contract: 3, report: 4, other: 5 }

  belongs_to :project, inverse_of: :documents
  belongs_to :uploaded_by, class_name: "User", optional: true, inverse_of: :uploaded_documents

  # :purge removes the stored file immediately, with no background worker needed
  has_one_attached :file, dependent: :purge

  before_validation :default_title

  validates :title, presence: true, length: { maximum: 120 }
  validates :description, length: { maximum: 1000 }
  validate :acceptable_file, on: :create

  scope :in_active_projects, -> { joins(:project).where(projects: { archived_at: nil }) }

  private

  def default_title
    self.title = title.to_s.strip
    self.title = file.filename.base if title.blank? && file.attached?
  end

  def acceptable_file
    unless file.attached?
      errors.add(:file, "must be attached")
      return
    end

    if file.blob.byte_size > MAX_FILE_SIZE
      errors.add(:file, "is too large (the maximum is #{MAX_FILE_SIZE / 1.megabyte} MB)")
    end

    unless ALLOWED_TYPES.include?(file.blob.content_type)
      errors.add(:file, "type is not allowed. Use PDF, Word, Excel, PowerPoint, images, text, CSV or ZIP files")
    end
  end
end
