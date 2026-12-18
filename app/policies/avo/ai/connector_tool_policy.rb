# explicit_authorization refuses a resource with no policy, and avo-ai ships none for tool rows. Answer as avo-ai's
# own tool routes do, from the connection, so the panel and the MCP server both leave a tool's setting to its owner.
class Avo::Ai::ConnectorToolPolicy < ApplicationPolicy
  def index? = connection.index?
  def show? = connection.show?
  def update? = connection.update?

  private

  def connection = Avo::Ai::ConnectorPolicy.new(user, record.try(:connector) || Avo::Ai::Connector)
end
