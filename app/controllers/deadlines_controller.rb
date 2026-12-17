class DeadlinesController < ApplicationController
  RANGES = [7, 30, 90].freeze

  def index
    skip_policy_scope # DeadlineFeed applies the Project and Task scopes itself

    feed  = DeadlineFeed.new(current_user)
    today = Date.current

    @view = params[:view] == "calendar" ? "calendar" : "list"
    @show = %w[all projects tasks].include?(params[:show]) ? params[:show] : "all"

    if @view == "calendar"
      @month = parse_month(params[:month])
      first  = @month.beginning_of_month.beginning_of_week(:monday)
      last   = @month.end_of_month.end_of_week(:monday)

      @weeks        = (first..last).to_a.each_slice(7).to_a
      @items_by_day = feed.items(kind: @show, from: first, to: last, include_completed: true)
                          .group_by(&:due_date)
    else
      @days = RANGES.include?(params[:days].to_i) ? params[:days].to_i : 30
      items = feed.items(kind: @show, to: today + @days)

      @overdue   = items.select { |i| i.due_date < today }
      @today     = items.select { |i| i.due_date == today }
      @this_week = items.select { |i| i.due_date > today && i.due_date <= today + 7 }
      @later     = items.select { |i| i.due_date > today + 7 }
    end
  end

  private

  def parse_month(value)
    Date.strptime(value.to_s, "%Y-%m")
  rescue ArgumentError
    Date.current.beginning_of_month
  end
end
