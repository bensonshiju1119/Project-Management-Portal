# Safe to run many times: every record is "find or create"

TEAM_TREE = {
  "AI-Factory"      => [],
  "AI-Lake"         => [],
  "Platform Team"   => ["Cloud Management Platform", "Frontend Development"],
  "Production Team" => [],
  "Sales Team"      => [],
  "Presales Team"   => []
}.freeze

TEAM_TREE.each do |name, children|
  parent = Team.find_or_create_by!(name: name, parent_id: nil)
  children.each { |child| Team.find_or_create_by!(name: child, parent: parent) }
end
puts "Teams: #{Team.count}"

# The one and only Super Admin (skipped if one already exists)
unless User.super_admin.exists?
  password = ENV.fetch("ADMIN_PASSWORD") do
    raise "Set ADMIN_PASSWORD before seeding production" if Rails.env.production?
    "Admin@12345"
  end
  User.create!(email: ENV.fetch("ADMIN_EMAIL", "admin@xaasio.com"),
               name: "Super Admin", role: :super_admin, password: password)
  puts "Super Admin created"
end

# Sample people: development only, never in production
if Rails.env.development?
  def seed_user(email:, name:, role:, team_names: [])
    user = User.find_or_initialize_by(email: email)
    user.assign_attributes(name: name, role: role, password: "Password@123") if user.new_record?
    user.save!
    team_names.each do |team_name|
      team = Team.find_by!(name: team_name)
      user.teams << team unless user.teams.include?(team)
    end
    user
  end

  seed_user(email: "pm@xaasio.com", name: "Project Manager", role: :project_manager)

    { "AI-Factory" => "aifactory", "AI-Lake" => "ailake", "Platform Team" => "platform",
    "Production Team" => "production", "Sales Team" => "sales", "Presales Team" => "presales"
  }.each do |team_name, slug|
    seed_user(email: "lead.#{slug}@xaasio.com", name: "#{team_name} Lead",
              role: :team_lead, team_names: [team_name])
    seed_user(email: "dev.#{slug}@xaasio.com", name: "#{team_name} Developer",
              role: :developer, team_names: [team_name])
  end

  seed_user(email: "dev.cmp@xaasio.com", name: "CMP Developer",
            role: :developer, team_names: ["Cloud Management Platform"])
  seed_user(email: "dev.frontend@xaasio.com", name: "Frontend Developer",
            role: :developer, team_names: ["Frontend Development"])

  puts "Sample users created. Password for all of them: Password@123"
end

# Sample projects: development only
if Rails.env.development?
  pm = User.find_by!(email: "pm@xaasio.com")

  [
    ["Cloud Management Portal", "Self-service portal for managing customer clouds.",
     :in_progress, -30, 20, ["Cloud Management Platform", "Frontend Development"]],
    ["AI Data Lake Migration", "Move analytics data into the new lake.",
     :not_started, 7, 60, ["AI-Lake", "Production Team"]],
    ["Customer Demo Environment", "Demo setup for the sales team.",
     :review, -60, -3, ["Presales Team", "Platform Team"]],
    ["Legacy Cleanup", "Retire old services.",
     :on_hold, -90, 30, ["Production Team"]]
  ].each do |name, description, status, start_offset, due_offset, team_names|
    Project.find_or_create_by!(name: name) do |project|
      project.description = description
      project.status      = status
      project.start_date  = Date.current + start_offset
      project.due_date    = Date.current + due_offset
      project.created_by  = pm
      project.teams       = Team.where(name: team_names)
    end
  end

  puts "Projects: #{Project.count}"
end

# Sample tasks: development only
if Rails.env.development?
  seed_user(email: "dev2.cmp@xaasio.com", name: "CMP Developer 2",
            role: :developer, team_names: ["Cloud Management Platform"])

  pm = User.find_by!(email: "pm@xaasio.com")

  # [project, title, team, assignee email (nil = whole team), priority, status, due in days]
  [
    ["Cloud Management Portal", "Design service catalog UI", "Frontend Development", "dev.frontend@xaasio.com", :high,   :in_progress,  7],
    ["Cloud Management Portal", "Build tenant onboarding API", "Cloud Management Platform", "dev.cmp@xaasio.com", :urgent, :review,       3],
    ["Cloud Management Portal", "Write deployment runbook",     "Cloud Management Platform", nil,                 :medium, :not_started,  15],
    ["Cloud Management Portal", "Set up CI pipeline",           "Cloud Management Platform", "dev.cmp@xaasio.com", :medium, :completed,   -10],
    ["AI Data Lake Migration",  "Inventory source datasets",    "AI-Lake",                   "dev.ailake@xaasio.com", :high, :not_started, 14],
    ["AI Data Lake Migration",  "Plan cutover window",          "Production Team",           nil,                 :medium, :not_started,  30],
    ["Customer Demo Environment", "Prepare demo script",        "Presales Team",             "dev.presales@xaasio.com", :high, :review,    -3],
    ["Customer Demo Environment", "Provision demo VMs",         "Platform Team",             "dev.platform@xaasio.com", :urgent, :in_progress, -1],
    ["Legacy Cleanup",          "Decommission old API",         "Production Team",           "dev.production@xaasio.com", :low, :on_hold,  45]
  ].each do |project_name, title, team_name, email, priority, status, due|
    project = Project.find_by(name: project_name)
    next unless project

    Task.find_or_create_by!(project: project, title: title) do |task|
      task.team       = Team.find_by!(name: team_name)
      task.assignee   = email && User.find_by!(email: email)
      task.priority   = priority
      task.status     = status
      task.due_date   = Date.current + due
      task.created_by = pm
    end
  end

  puts "Tasks: #{Task.count}"
end

# Extra sample deadlines: development only
if Rails.env.development?
  pm      = User.find_by!(email: "pm@xaasio.com")
  project = Project.find_by(name: "Cloud Management Portal")

  if project
    [
      ["Weekly status report", "Frontend Development", "dev.frontend@xaasio.com", :medium, 0],
      ["Security review",      "Cloud Management Platform", "dev2.cmp@xaasio.com", :high,   5]
    ].each do |title, team_name, email, priority, due|
      Task.find_or_create_by!(project: project, title: title) do |task|
        task.team       = Team.find_by!(name: team_name)
        task.assignee   = User.find_by!(email: email)
        task.priority   = priority
        task.status     = :in_progress
        task.due_date   = Date.current + due
        task.created_by = pm
      end
    end
  end

  puts "Tasks: #{Task.count}"
end

# Sample documents: development only
if Rails.env.development?
  pm = User.find_by!(email: "pm@xaasio.com")

  [
    ["Cloud Management Portal", "Requirements specification", :requirements, "requirements.txt",
     "Portal requirements\n- Tenant onboarding\n- Service catalog\n- Role-based access\n"],
    ["Cloud Management Portal", "Architecture overview", :design, "architecture.txt",
     "Architecture\nRails app, PostgreSQL, Sidekiq workers.\n"],
    ["Cloud Management Portal", "Release checklist", :technical, "release-checklist.txt",
     "1. Run tests\n2. Back up the database\n3. Deploy\n"],
    ["Customer Demo Environment", "Demo agreement", :contract, "demo-agreement.txt",
     "Demo environment agreement (sample).\n"]
  ].each do |project_name, title, category, filename, body|
    project = Project.find_by(name: project_name)
    next unless project
    next if project.documents.exists?(title: title)

    document = project.documents.new(title: title, category: category,
                                     uploaded_by: pm, description: "Sample document.")
    document.file.attach(io: StringIO.new(body), filename: filename, content_type: "text/plain")
    document.save!
  end

  puts "Documents: #{ProjectDocument.count}"
end

# More sample tasks so progress and contribution charts have data: development only
if Rails.env.development?
  pm = User.find_by!(email: "pm@xaasio.com")

  # [project, title, team, assignee email, status, due in days]
  [
    ["Cloud Management Portal", "Build navigation bar",        "Frontend Development",      "dev.frontend@xaasio.com", :completed,   -12],
    ["Cloud Management Portal", "Create login page",           "Frontend Development",      "dev.frontend@xaasio.com", :completed,    -8],
    ["Cloud Management Portal", "Style dashboard cards",       "Frontend Development",      "dev.frontend@xaasio.com", :completed,    -4],
    ["Cloud Management Portal", "Responsive layout",           "Frontend Development",      "dev.frontend@xaasio.com", :in_progress,  10],
    ["Cloud Management Portal", "Database schema design",      "Cloud Management Platform", "dev.cmp@xaasio.com",      :completed,   -20],
    ["AI Data Lake Migration",  "Set up storage buckets",      "AI-Lake",                   "dev.ailake@xaasio.com",   :completed,    -5],
    ["AI Data Lake Migration",  "Define retention policy",     "Production Team",           "dev.production@xaasio.com", :in_progress, 12],
    ["Customer Demo Environment", "Book demo room",            "Presales Team",             "dev.presales@xaasio.com", :completed,    -9]
  ].each do |project_name, title, team_name, email, status, due|
    project = Project.find_by(name: project_name)
    next unless project

    Task.find_or_create_by!(project: project, title: title) do |task|
      task.team       = Team.find_by!(name: team_name)
      task.assignee   = User.find_by!(email: email)
      task.priority   = :medium
      task.status     = status
      task.due_date   = Date.current + due
      task.created_by = pm
    end
  end

  puts "Tasks: #{Task.count}"
end

# Sample servers and project links: development only
if Rails.env.development?
  servers = {}

  [
    ["dev-app-01",   :virtual_machine, :development, "dev-app-01.xaasio.example",   "10.10.1.11",    :online,      "Developer sandbox."],
    ["stg-app-01",   :virtual_machine, :staging,     "stg-app-01.xaasio.example",   "10.10.2.11",    :online,      "Pre-release testing."],
    ["prod-app-01",  :virtual_machine, :production,  "prod-app-01.xaasio.example",  "203.0.113.10",  :online,      "Main application server."],
    ["prod-db-01",   :physical,        :production,  "prod-db-01.xaasio.example",   "203.0.113.20",  :online,      "Primary database."],
    ["lake-node-01", :physical,        :production,  "lake-node-01.xaasio.example", "203.0.113.31",  :maintenance, "Storage node, disk replacement planned."],
    ["demo-vm-01",   :cloud_instance,  :staging,     nil,                           "198.51.100.7",  :offline,     "Customer demo instance."]
  ].each do |name, kind, environment, hostname, ip, status, notes|
    servers[name] = Server.find_or_create_by!(name: name) do |server|
      server.kind        = kind
      server.environment = environment
      server.hostname    = hostname
      server.ip_address  = ip
      server.status      = status
      server.notes       = notes
    end
  end

  {
    "Cloud Management Portal"   => %w[dev-app-01 stg-app-01 prod-app-01],
    "AI Data Lake Migration"    => %w[lake-node-01 prod-db-01],
    "Customer Demo Environment" => %w[demo-vm-01],
    "Legacy Cleanup"            => %w[prod-app-01]
  }.each do |project_name, server_names|
    project = Project.find_by(name: project_name)
    next unless project

    server_names.each do |server_name|
      server = servers.fetch(server_name)
      project.servers << server unless project.servers.include?(server)
    end
  end

  puts "Servers: #{Server.count}, links: #{ProjectServer.count}"
end

# Tasks that fall inside the reminder windows: development only
if Rails.env.development?
  pm      = User.find_by!(email: "pm@xaasio.com")
  project = Project.find_by(name: "Cloud Management Portal")

  if project
    [
      ["Update runbook",         "Cloud Management Platform", "dev.cmp@xaasio.com", 3],
      ["Prepare release notes",  "Frontend Development",      nil,                  1]
    ].each do |title, team_name, email, due|
      Task.find_or_create_by!(project: project, title: title) do |task|
        task.team       = Team.find_by!(name: team_name)
        task.assignee   = email && User.find_by!(email: email)
        task.priority   = :medium
        task.status     = :not_started
        task.due_date   = Date.current + due
        task.created_by = pm
      end
    end
  end

  puts "Tasks: #{Task.count}"
end
