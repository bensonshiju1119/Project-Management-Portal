class ProjectsController < ApplicationController
  before_action :set_organization, only: %i[new create]
  before_action :set_project,      only: %i[show destroy]

  def new
    @project = @organization.projects.new
    authorize @project
  end

  def create
    @project = @organization.projects.new(project_params)
    authorize @project

    if @project.save
      audit!("project.created", @project, organization: @organization,
             metadata: { name: @project.name })
      redirect_to @project, notice: "Project created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @servers = @project.servers.order(:name)
  end

  def destroy
    organization = @project.organization
    @project.destroy
    audit!("project.deleted", @project, organization: organization,
           metadata: { name: @project.name })
    redirect_to organization, notice: "Project deleted."
  end

  private

  def set_organization
    @organization = policy_scope(Organization).find(params[:organization_id])
  end

  def set_project
    @project = policy_scope(Project).find(params[:id])
    authorize @project
  end

  def project_params
    params.require(:project).permit(:name)
  end
end
