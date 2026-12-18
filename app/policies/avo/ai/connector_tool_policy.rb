# explicit_authorization refuses a resource with no policy, and avo-ai ships none for tool rows: its controller
# asks Avo::Ai::ConnectorPolicy about the connection on every tool route, so that stays the real check.
class Avo::Ai::ConnectorToolPolicy < BaseAvoPolicy
end
