class ServersController < ApplicationController
  before_action :set_server, only: %i[show edit update destroy]

  def index
    @environment = Server.environments.key?(params[:environment]) ? params[:environment] : nil
    @status      = Server.statuses.key?(params[:status]) ? params[:status] : nil
    @query       = params[:q].to_s.strip.first(100)

    servers = policy_scope(Server).includes(:projects)
    servers = servers.where(environment: @environment) if @environment
    servers = servers.where(status: @status)           if @status
    if @query.present?
      servers = servers.where("servers.name ILIKE :q OR servers.hostname ILIKE :q OR servers.ip_address ILIKE :q",
                              q: "%#{Server.sanitize_sql_like(@query)}%")
    end

    @servers          = servers.order(:environment, :name)
    @visible_projects = policy_scope(Project).index_by(&:id)
  end

  def show
    authorize @server
    @projects = policy_scope(Project).joins(:project_servers)
                                     .where(project_servers: { server_id: @server.id })
                                     .order(:name)
  end

  def new
    @server = Server.new
    authorize @server
  end

  def create
    @server = Server.new(server_params)
    authorize @server

    if @server.save
      audit!("server.created", @server, metadata: audit_data(@server))
      redirect_to @server, notice: "Server added."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @server
  end

  def update
    authorize @server

    if @server.update(server_params)
      changed = @server.saved_changes.keys - %w[updated_at]
      audit!("server.updated", @server,
             metadata: audit_data(@server).merge(changed: changed.join(", ")))
      redirect_to @server, notice: "Server updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @server
    data = audit_data(@server).merge(linked_projects: @server.project_servers.count)

    @server.destroy
    audit!("server.deleted", @server, metadata: data)
    redirect_to servers_path, notice: "Server deleted."
  end

  private

  def set_server
    @server = policy_scope(Server).find(params[:id])
  end

  def server_params
    params.require(:server).permit(:name, :kind, :environment, :hostname, :ip_address, :status, :notes)
  end

  def audit_data(server)
    { name: server.name, environment: server.environment, status: server.status,
      address: server.address_label }
  end
end
