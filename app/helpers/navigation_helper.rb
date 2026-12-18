module NavigationHelper
  ALL_ROLES  = %w[developer team_lead project_manager super_admin].freeze
  LEADERSHIP = %w[team_lead project_manager super_admin].freeze
  MANAGEMENT = %w[project_manager super_admin].freeze

  ROLE_STYLES = {
    "super_admin"     => "bg-purple-100 text-purple-800",
    "project_manager" => "bg-blue-100 text-blue-800",
    "team_lead"       => "bg-green-100 text-green-800",
    "developer"       => "bg-gray-200 text-gray-700"
  }.freeze

  ROLE_DESCRIPTIONS = {
    "super_admin"     => "Full access to users, teams, projects, servers, reports and system settings.",
    "project_manager" => "Create and manage projects, deadlines, assignments and documents; track every team's progress; send and view project emails.",
    "team_lead"       => "Manage your team's assignments and status, track your team's progress and contributions, and upload project documents.",
    "developer"       => "See the projects and tasks assigned to you or your team, update task status and add progress notes."
  }.freeze

  # path: nil means "not built yet"
  def sidebar_items
    [
      { label: "Dashboard",          path: root_path,       roles: ALL_ROLES },
      { label: "Projects",           path: projects_path,   roles: ALL_ROLES },
      { label: "Deadlines",          path: deadlines_path,  roles: ALL_ROLES, badge: deadline_alert_count },
      { label: "Project Documents",  path: project_documents_path, roles: ALL_ROLES },
      { label: "Team Details",       path: teams_path,      roles: ALL_ROLES },
      { label: "Assignments",        path: tasks_path,      roles: ALL_ROLES },
      { label: "Status",             path: status_path,     roles: ALL_ROLES },
      { label: "Team Progress",      path: team_progress_path,      roles: LEADERSHIP },
      { label: "Team Contributions", path: team_contributions_path, roles: LEADERSHIP },
      { label: "Server Details",     path: servers_path,          roles: ALL_ROLES },
      { label: "Emails",             path: email_logs_path,       roles: MANAGEMENT },
      { label: "Audit Log",          path: audit_logs_path, roles: %w[super_admin] }
    ].select { |item| item[:roles].include?(current_user.role) }
  end

  def sidebar_link(item)
    base = "flex justify-between items-center rounded px-3 py-2 text-sm"

    if item[:path].nil?
      content_tag(:span, class: "#{base} text-gray-500 cursor-not-allowed") do
        safe_join([item[:label], content_tag(:span, "soon", class: "text-xs bg-gray-800 rounded px-2 py-0.5")])
      end
    else
      css   = sidebar_active?(item[:path]) ? "bg-gray-700 text-white font-semibold" : "text-gray-300 hover:bg-gray-800"
      badge = if item[:badge].to_i.positive?
                content_tag(:span, item[:badge], class: "text-xs bg-red-600 text-white rounded-full px-2 py-0.5")
              end

      link_to item[:path], class: "#{base} #{css}" do
        safe_join([item[:label], badge].compact)
      end
    end
  end

  def sidebar_active?(path)
    return request.path == path if path == root_path
    request.path.start_with?(path)
  end

  # Overdue items plus items due in the next 3 days (computed once per request)
  def deadline_alert_count
    @deadline_alert_count ||= DeadlineFeed.new(current_user).alert_count
  end

  def role_badge(user)
    content_tag(:span, user.role.titleize,
                class: "px-2 py-0.5 rounded text-xs font-medium #{ROLE_STYLES[user.role]}")
  end

  def role_description(user)
    ROLE_DESCRIPTIONS[user.role]
  end
end
