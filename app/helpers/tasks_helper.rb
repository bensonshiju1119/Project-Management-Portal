module TasksHelper
  PRIORITY_STYLES = {
    "low"    => "bg-gray-100 text-gray-700",
    "medium" => "bg-blue-100 text-blue-800",
    "high"   => "bg-orange-100 text-orange-800",
    "urgent" => "bg-red-100 text-red-800"
  }.freeze

  def priority_badge(priority)
    content_tag(:span, priority.humanize,
                class: "px-2 py-0.5 rounded text-xs font-medium #{PRIORITY_STYLES[priority]}")
  end

  def assignee_label(task)
    task.assignee&.display_name || "Whole team"
  end

  def progress_bar(done, total)
    percent = total.zero? ? 0 : (done * 100.0 / total).round

    content_tag(:div, class: "flex items-center gap-2") do
      track = content_tag(:div, class: "w-32 bg-gray-200 rounded h-2") do
        content_tag(:div, "", class: "bg-green-500 h-2 rounded", style: "width: #{percent}%")
      end
      label = content_tag(:span, "#{done}/#{total} (#{percent}%)", class: "text-xs text-gray-600")
      safe_join([track, label])
    end
  end
end
