# Calculates per-team task statistics for each project a user can see.
#
# Visibility: projects come from the user's Project policy scope. Rows are limited
# to the teams the user may see (all for managers, own teams for team leads).
# Percentages for leads are still measured against the whole project, so the
# counts deliberately include other teams' tasks as aggregate numbers only.
class TeamStats
  Counts = Struct.new(:total, :completed, :in_progress, :review, :not_started, :on_hold, :overdue,
                      keyword_init: true) do
    def self.empty
      new(total: 0, completed: 0, in_progress: 0, review: 0, not_started: 0, on_hold: 0, overdue: 0)
    end

    def self.of(tasks)
      today = Date.current
      new(total:       tasks.size,
          completed:   tasks.count(&:completed?),
          in_progress: tasks.count(&:in_progress?),
          review:      tasks.count(&:review?),
          not_started: tasks.count(&:not_started?),
          on_hold:     tasks.count(&:on_hold?),
          overdue:     tasks.count { |t| !t.completed? && t.due_date && t.due_date < today })
    end

    def active  = in_progress + review
    def waiting = not_started + on_hold

    def progress
      total.zero? ? 0 : (completed * 100.0 / total).round
    end

    def merge(other)
      Counts.new(**to_h.merge(other.to_h) { |_key, mine, theirs| mine + theirs })
    end
  end

  Row   = Struct.new(:team, :counts, :contribution)  # contribution: % of the project's completed tasks, or nil
  Block = Struct.new(:project, :rows, :totals)       # totals cover the whole project

  def initialize(user, project_id: nil)
    @user       = user
    @project_id = project_id
  end

  def project_options
    Pundit.policy_scope!(@user, Project).active.order(:name)
  end

  def blocks
    @blocks ||= build_blocks
  end

  # One row per team across all the projects in `blocks`
  def team_summary
    by_team = blocks.flat_map(&:rows).group_by { |row| row.team.id }

    teams = Team.includes(:parent)
    teams = teams.where(id: visible_team_ids) if visible_team_ids
    teams = teams.where(id: by_team.keys)     if @project_id

    teams.map do |team|
      counts = (by_team[team.id] || []).map(&:counts).reduce(Counts.empty) { |sum, c| sum.merge(c) }
      Row.new(team, counts, nil)
    end.sort_by { |row| row.team.full_name }
  end

  private

  # nil means "every team" (managers)
  def visible_team_ids
    return @visible_team_ids if defined?(@visible_team_ids)

    @visible_team_ids = @user.manager? ? nil : @user.visible_team_ids
  end

  def project_scope
    scope = Pundit.policy_scope!(@user, Project).active.includes(:teams).order(:name)
    scope = scope.where(id: @project_id) if @project_id
    scope
  end

  def build_blocks
    projects = project_scope.to_a
    return [] if projects.empty?

    tasks = Task.where(project_id: projects.map(&:id))
                .select(:project_id, :team_id, :status, :due_date).to_a

    by_pair    = tasks.group_by { |task| [task.project_id, task.team_id] }
    by_project = tasks.group_by(&:project_id)
    all_ids    = tasks.map(&:team_id) | projects.flat_map(&:team_ids)
    teams      = Team.includes(:parent).where(id: all_ids).index_by(&:id)

    projects.map do |project|
      project_tasks   = by_project[project.id] || []
      completed_total = project_tasks.count(&:completed?)

      team_ids = project.team_ids | project_tasks.map(&:team_id)
      team_ids &= visible_team_ids if visible_team_ids

      rows = team_ids.filter_map { |id| teams[id] }.sort_by(&:full_name).map do |team|
        counts       = Counts.of(by_pair[[project.id, team.id]] || [])
        contribution = completed_total.zero? ? nil : (counts.completed * 100.0 / completed_total).round
        Row.new(team, counts, contribution)
      end

      Block.new(project, rows, Counts.of(project_tasks))
    end
  end
end
