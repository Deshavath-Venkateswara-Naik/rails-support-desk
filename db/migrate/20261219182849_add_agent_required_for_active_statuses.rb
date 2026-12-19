class AddAgentRequiredForActiveStatuses < ActiveRecord::Migration[8.1]
  def change
    # A ticket that is being worked on or resolved must have an assigned agent.
    add_check_constraint :tickets, "status = 'open' OR agent_id IS NOT NULL", name: "tickets_active_requires_agent_check"
  end
end
