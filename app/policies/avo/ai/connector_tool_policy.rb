# explicit_authorization refuses a resource with no policy, and avo-ai ships none for tool rows. Answer from the
# connection, as avo-ai's own tool routes do, so a tool's setting stays its owner's wherever Avo asks.
class Avo::Ai::ConnectorToolPolicy < ApplicationPolicy
  def show? = connection.show?
  def update? = connection.update?

  private

  def connection = Avo::Ai::ConnectorPolicy.new(user, record.try(:connector) || Avo::Ai::Connector)
end
