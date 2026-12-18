cat > app/models/project_server.rb << 'EOF'
class ProjectServer < ApplicationRecord
  belongs_to :project
  belongs_to :server

  validates :server_id, uniqueness: { scope: :project_id }
end
EOF