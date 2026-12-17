module ProjectsHelper
  STATUS_STYLES = {
    "not_started" => "bg-gray-200 text-gray-700",
    "in_progress" => "bg-blue-100 text-blue-800",
    "review"      => "bg-yellow-100 text-yellow-800",
    "completed"   => "bg-green-100 text-green-800",
    "on_hold"     => "bg-red-100 text-red-800"
  }.freeze

  def status_badge(status)
    content_tag(:span, status.humanize,
                class: "px-2 py-0.5 rounded text-xs font-medium #{STATUS_STYLES[status]}")
  end

  def tab_class(active)
    base = "px-3 py-1 rounded"
    active ? "#{base} bg-gray-900 text-white" : "#{base} bg-white border text-gray-700 hover:bg-gray-100"
  end

  def deadline_label(project)
    return content_tag(:span, "No deadline", class: "text-gray-400") if project.due_date.blank?

    date = project.due_date.strftime("%d %b %Y")
    days = project.days_until_due

    if project.overdue?
      content_tag(:span, "#{date} · overdue by #{pluralize(-days, 'day')}", class: "text-red-700 font-medium")
    elsif project.completed? || project.archived?
      content_tag(:span, date)
    elsif days <= 7
      label = days.zero? ? "due today" : "due in #{pluralize(days, 'day')}"
      content_tag(:span, "#{date} · #{label}", class: "text-amber-700")
    else
      content_tag(:span, date)
    end
  end
end
