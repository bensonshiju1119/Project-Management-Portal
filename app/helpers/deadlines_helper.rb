module DeadlinesHelper
  def kind_badge(item)
    if item.project?
      content_tag(:span, "Project", class: "px-2 py-0.5 rounded text-xs font-medium bg-purple-100 text-purple-800")
    else
      content_tag(:span, "Task", class: "px-2 py-0.5 rounded text-xs font-medium bg-blue-100 text-blue-800")
    end
  end

  def item_due_text(item)
    date = item.due_date.strftime("%d %b %Y")

    if item.completed?
      date
    elsif item.overdue?
      content_tag(:span, "#{date} · overdue by #{pluralize(-item.days_until, 'day')}",
                  class: "text-red-700 font-medium")
    elsif item.days_until.zero?
      content_tag(:span, "#{date} · due today", class: "text-amber-700 font-medium")
    elsif item.days_until <= 7
      content_tag(:span, "#{date} · due in #{pluralize(item.days_until, 'day')}", class: "text-amber-700")
    else
      date
    end
  end

  def calendar_chip_class(item)
    base = "block truncate rounded px-1.5 py-0.5 text-xs"

    if item.completed?
      "#{base} bg-gray-100 text-gray-500 line-through"
    elsif item.overdue?
      "#{base} bg-red-100 text-red-800"
    elsif item.project?
      "#{base} bg-purple-100 text-purple-800"
    else
      "#{base} bg-blue-100 text-blue-800"
    end
  end
end
