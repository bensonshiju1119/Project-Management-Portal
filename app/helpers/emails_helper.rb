module EmailsHelper
  KIND_LABELS = {
    "assignment"        => "Assignment",
    "status_update"     => "Status update",
    "deadline_reminder" => "Deadline reminder",
    "manual"            => "Manual"
  }.freeze

  KIND_STYLES = {
    "assignment"        => "bg-blue-100 text-blue-800",
    "status_update"     => "bg-purple-100 text-purple-800",
    "deadline_reminder" => "bg-amber-100 text-amber-800",
    "manual"            => "bg-gray-200 text-gray-700"
  }.freeze

  EMAIL_STATUS_STYLES = {
    "queued" => "bg-yellow-100 text-yellow-800",
    "sent"   => "bg-green-100 text-green-800",
    "failed" => "bg-red-100 text-red-800"
  }.freeze

  def email_kind_badge(kind)
    content_tag(:span, KIND_LABELS.fetch(kind, kind.humanize),
                class: "px-2 py-0.5 rounded text-xs font-medium #{KIND_STYLES[kind]}")
  end

  def email_status_badge(status)
    content_tag(:span, status.humanize,
                class: "px-2 py-0.5 rounded text-xs font-medium #{EMAIL_STATUS_STYLES[status]}")
  end

  def email_kind_options
    EmailLog.kinds.keys.map { |kind| [KIND_LABELS.fetch(kind, kind.humanize), kind] }
  end
end
