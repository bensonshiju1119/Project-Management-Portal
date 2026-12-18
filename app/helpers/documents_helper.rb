module DocumentsHelper
  CATEGORY_STYLES = {
    "requirements" => "bg-purple-100 text-purple-800",
    "design"       => "bg-pink-100 text-pink-800",
    "technical"    => "bg-blue-100 text-blue-800",
    "contract"     => "bg-amber-100 text-amber-800",
    "report"       => "bg-green-100 text-green-800",
    "other"        => "bg-gray-200 text-gray-700"
  }.freeze

  def category_badge(category)
    content_tag(:span, category.humanize,
                class: "px-2 py-0.5 rounded text-xs font-medium #{CATEGORY_STYLES[category]}")
  end

  def file_kind(document)
    case document.file.content_type.to_s
    when "application/pdf"              then "PDF"
    when %r{\Aimage/}                   then "Image"
    when /word/                         then "Word"
    when /excel|spreadsheet|csv/        then "Spreadsheet"
    when /powerpoint|presentation/      then "Slides"
    when /zip/                          then "Archive"
    when %r{\Atext/}                    then "Text"
    else "File"
    end
  end

  def file_summary(document)
    "#{file_kind(document)} · #{number_to_human_size(document.file.byte_size)}"
  end
end
