class OrganizationsController < ApplicationController
  def index
    @organizations = policy_scope(Organization)
  end

  def show
    @organization = policy_scope(Organization).find(params[:id])
    authorize @organization
    @memberships = @organization.memberships.includes(:user)
    @projects    = @organization.projects.order(:name)
  end

  def new
    @organization = Organization.new
    authorize @organization
  end

  def create
    @organization = Organization.new(organization_params)
    authorize @organization

    ActiveRecord::Base.transaction do
      @organization.save!
      @organization.memberships.create!(user: current_user, role: :org_admin)
      audit!("organization.created", @organization, organization: @organization,
             metadata: { name: @organization.name })
    end

    redirect_to @organization, notice: "Organization created."
  rescue ActiveRecord::RecordInvalid
    render :new, status: :unprocessable_entity
  end

  private

  def organization_params
    params.require(:organization).permit(:name)
  end
end
