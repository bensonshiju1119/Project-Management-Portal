class ServersController < ApplicationController
  before_action :set_project, only: %i[new create]
  before_action :set_server,  only: %i[show destroy start stop]

  def new
    @server = @project.servers.new
    authorize @server
  end

  def create
    @server = @project.servers.new(server_params)
    authorize @server

    if @server.save
      ProvisionServerJob.perform_later(@server)
      audit!("server.created", @server, organization: @project.organization,
             metadata: { name: @server.name, region: @server.region, size: @server.size })
      redirect_to @server, notice: "Server is being provisioned."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
  end

  def start
    unless @server.can_start?
      return redirect_to(@server, alert: "This server can't be started right now.")
    end

    @server.starting!
    PowerServerJob.perform_later(@server, "start")
    audit!("server.start_requested", @server, organization: @server.organization,
           metadata: { name: @server.name })
    redirect_to @server, notice: "Starting server…"
  end

  def stop
    unless @server.can_stop?
      return redirect_to(@server, alert: "This server can't be stopped right now.")
    end

    @server.stopping!
    PowerServerJob.perform_later(@server, "stop")
    audit!("server.stop_requested", @server, organization: @server.organization,
           metadata: { name: @server.name })
    redirect_to @server, notice: "Stopping server…"
  end

  def destroy
    project = @server.project
    @server.destroy
    audit!("server.deleted", @server, organization: project.organization,
           metadata: { name: @server.name })
    redirect_to project, notice: "Server deleted."
  end

  private

  def set_project
    @project = policy_scope(Project).find(params[:project_id])
  end

  def set_server
    @server = policy_scope(Server).find(params[:id])
    authorize @server
  end

  def server_params
    params.require(:server).permit(:name, :region, :size)
  end
end
