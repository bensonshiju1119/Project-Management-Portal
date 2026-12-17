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
