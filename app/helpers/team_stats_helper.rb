module TeamStatsHelper
  # Bar segments, left to right. Colours are real values because they are
  # set inline (Tailwind can't see classes that are built at runtime).
  SEGMENTS = [
    [:completed,   "Completed",   "#22c55e"],
    [:review,      "In review",   "#eab308"],
    [:in_progress, "In progress", "#3b82f6"],
    [:on_hold,     "On hold",     "#ef4444"],
    [:not_started, "Not started", "#d1d5db"]
  ].freeze

  PALETTE = %w[#3b82f6 #22c55e #f59e0b #a855f7 #ef4444 #14b8a6 #ec4899 #64748b].freeze

  def team_color(index)
    PALETTE[index % PALETTE.size]
  end

  # A horizontal bar split by task status
  def stacked_bar(counts)
    if counts.total.zero?
      return content_tag(:span, "No tasks yet", class: "text-xs text-gray-400 italic")
    end

    summary = SEGMENTS.map { |key, label, _| "#{label}: #{counts.public_send(key)}" }.join(", ")

    content_tag(:div, class: "flex h-3 w-full overflow-hidden rounded bg-gray-200",
                      role: "img", aria: { label: summary }) do
      safe_join(SEGMENTS.filter_map do |key, label, color|
        value = counts.public_send(key)
        next if value.zero?

        width = format("%.2f", value * 100.0 / counts.total)
        content_tag(:div, "", title: "#{label}: #{value}",
                              style: "width: #{width}%; background-color: #{color}")
      end)
    end
  end

  # A donut chart drawn with a CSS conic-gradient. slices: [[label, value, colour], ...]
  def donut_chart(slices, center_label)
    total = slices.sum { |_label, value, _color| value }.to_f

    if total.zero?
      return content_tag(:span, "No completed tasks yet", class: "text-xs text-gray-400 italic")
    end

    start = 0.0
    stops = slices.map do |_label, value, color|
      stop = start + value * 100.0 / total
      part = "#{color} #{format('%.2f', start)}% #{format('%.2f', stop)}%"
      start = stop
      part
    end

    description = slices.map { |label, value, _| "#{label}: #{value}" }.join(", ")

    content_tag(:div, class: "relative inline-block", role: "img", aria: { label: description }) do
      ring = content_tag(:div, "", class: "rounded-full",
                                   style: "width: 9rem; height: 9rem; background: conic-gradient(#{stops.join(', ')})")
      hole = content_tag(:div, center_label,
                         class: "absolute rounded-full bg-white flex items-center justify-center text-sm font-semibold text-center",
                         style: "inset: 1.75rem")
      safe_join([ring, hole])
    end
  end
end
