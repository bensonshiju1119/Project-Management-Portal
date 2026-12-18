module ServersHelper
  ENVIRONMENT_LABELS = { "development" => "Dev", "staging" => "Staging", "production" => "Production" }.freeze

  ENVIRONMENT_STYLES = {
    "development" => "bg-blue-100 text-blue-800",
    "staging"     => "bg-yellow-100 text-yellow-800",
    "production"  => "bg-purple-100 text-purple-800"
  }.freeze

  SERVER_STATUS_STYLES = {
    "online"      => "bg-green-100 text-green-800",
    "offline"     => "bg-red-100 text-red-800",
    "maintenance" => "bg-yellow-100 text-yellow-800"
  }.freeze

  KIND_LABELS = {
    "physical"        => "Physical server",
    "virtual_machine" => "Virtual machine",
    "cloud_instance"  => "Cloud instance"
  }.freeze

  def environment_label(environment) = ENVIRONMENT_LABELS.fetch(environment, environment.humanize)
  def kind_label(kind)               = KIND_LABELS.fetch(kind, kind.humanize)

  def environment_badge(environment)
    content_tag(:span, environment_label(environment),
                class: "px-2 py-0.5 rounded text-xs font-medium #{ENVIRONMENT_STYLES[environment]}")
  end

  def server_status_badge(status)
    content_tag(:span, status.humanize,
                class: "px-2 py-0.5 rounded text-xs font-medium #{SERVER_STATUS_STYLES[status]}")
  end

  def environment_options = Server.environments.keys.map { |e| [environment_label(e), e] }
  def kind_options        = Server.kinds.keys.map { |k| [kind_label(k), k] }
  def server_status_options = Server.statuses.keys.map { |s| [s.humanize, s] }
end
