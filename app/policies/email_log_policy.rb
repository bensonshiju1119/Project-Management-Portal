class EmailLogPolicy < ApplicationPolicy
  def index?  = user.manager?
  def show?   = user.manager?
  def new?    = user.manager?
  def create? = user.manager?
  def remind? = user.manager?
  def resend? = user.manager? && record.failed?

  class Scope < Scope
    def resolve
      user.manager? ? scope.all : scope.none
    end
  end
end
