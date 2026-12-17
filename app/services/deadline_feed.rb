# Collects project and task deadlines for one user, using the same
# visibility rules (policy scopes) as the rest of the app.
class DeadlineFeed
  Item = Struct.new(:kind, :record, :title, :due_date, :status, :context, keyword_init: true) do
    def project?   = kind == :project
    def task?      = kind == :task
    def completed? = status == "completed"
    def days_until = (due_date - Date.current).to_i
    def overdue?   = !completed? && due_date < Date.current
  end

  def initialize(user)
    @user = user
  end

  # kind: "all", "projects" or "tasks". from/to are optional dates.
  def items(kind: "all", from: nil, to: nil, include_completed: false)
    list = []
    list.concat(project_items(from, to, include_completed)) unless kind == "tasks"
    list.concat(task_items(from, to, include_completed))    unless kind == "projects"
    list.sort_by { |item| [item.due_date, item.kind.to_s, item.title.downcase] }
  end

  # Overdue items plus items due within the next `days` days
  def alert_count(days: 3)
    limit = Date.current + days
    project_scope(nil, limit, false).count + task_scope(nil, limit, false).count
  end

  private

  def project_scope(from, to, include_completed)
    scope = Pundit.policy_scope!(@user, Project).active.where.not(due_date: nil)
    scope = scope.where.not(status: :completed) unless include_completed
    scope = scope.where("projects.due_date >= ?", from) if from
    scope = scope.where("projects.due_date <= ?", to)   if to
    scope
  end

  def task_scope(from, to, include_completed)
    scope = Pundit.policy_scope!(@user, Task).in_active_projects.where.not(due_date: nil)
    scope = scope.where.not(status: :completed) unless include_completed
    scope = scope.where("tasks.due_date >= ?", from) if from
    scope = scope.where("tasks.due_date <= ?", to)   if to
    scope
  end

  def project_items(from, to, include_completed)
    project_scope(from, to, include_completed).includes(:teams).map do |project|
      Item.new(kind: :project, record: project, title: project.name,
               due_date: project.due_date, status: project.status,
               context: project.teams.map(&:name).sort.to_sentence.presence || "No teams yet")
    end
  end

  def task_items(from, to, include_completed)
    task_scope(from, to, include_completed).includes(:project, :team).map do |task|
      Item.new(kind: :task, record: task, title: task.title,
               due_date: task.due_date, status: task.status,
               context: "#{task.project.name} · #{task.team.name}")
    end
  end
end
