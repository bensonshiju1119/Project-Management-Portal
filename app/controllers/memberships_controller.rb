class MembershipsController < ApplicationController
  before_action :set_organization

  def create
    @membership = @organization.memberships.new(role: valid_role)
    authorize @membership

    user = User.find_by(email: params[:email].to_s.strip.downcase)

    if user.nil?
      redirect_to @organization, alert: "No user found with that email."
    else
      @membership.user = user
      if @membership.save
        audit!("member.added", @membership, organization: @organization,
               metadata: { email: user.email, role: @membership.role })
        redirect_to @organization, notice: "#{user.email} added."
      else
        redirect_to @organization, alert: @membership.errors.full_messages.to_sentence
      end
    end
  end

  def update
    @membership = @organization.memberships.find(params[:id])
    authorize @membership
    old_role = @membership.role

    if @membership.update(role: valid_role)
      audit!("member.role_changed", @membership, organization: @organization,
             metadata: { email: @membership.user.email, from: old_role, to: @membership.role })
      redirect_to @organization, notice: "Role updated."
    else
      redirect_to @organization, alert: @membership.errors.full_messages.to_sentence
    end
  end

  def destroy
    @membership = @organization.memberships.find(params[:id])
    authorize @membership

    if @membership.destroy
      audit!("member.removed", @membership, organization: @organization,
             metadata: { email: @membership.user.email, role: @membership.role })
      if @membership.user == current_user
        redirect_to organizations_path, notice: "You left #{@organization.name}."
      else
        redirect_to @organization, notice: "Member removed."
      end
    else
      redirect_to @organization, alert: @membership.errors.full_messages.to_sentence
    end
  end

  private

  def set_organization
    @organization = policy_scope(Organization).find(params[:organization_id])
  end

  def valid_role
    Membership.roles.key?(params[:role]) ? params[:role] : "viewer"
  end
end
