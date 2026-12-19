module Tickets
  # Moves a ticket to its next status and records who did it, in one transaction.
  #
  #   Tickets::ChangeStatus.new.call(ticket: ticket, actor: agent, to_status: "in_progress")
  class ChangeStatus
    class Error < StandardError; end
    class NotAllowed < Error; end        # wrong person (permission problem)
    class InvalidTransition < Error; end # wrong step (e.g. open -> resolved)

    def call(ticket:, actor:, to_status:)
      to_status = to_status.to_s

      ticket.transaction do
        # Lock the row and re-read it, so two simultaneous changes cannot both win.
        ticket.lock!

        authorize!(ticket, actor)
        validate_transition!(ticket, to_status)

        from_status = ticket.status
        ticket.update!(status: to_status)
        ticket.status_changes.create!(changed_by: actor, from_status: from_status, to_status: to_status)
      end

      ticket
    end

    private

    def authorize!(ticket, actor)
      return if actor.agent? && ticket.agent_id == actor.id

      raise NotAllowed, "Only the assigned agent can change this ticket's status."
    end

    def validate_transition!(ticket, to_status)
      return if Ticket::NEXT_STATUS[ticket.status] == to_status

      raise InvalidTransition, "Cannot move a ticket from #{ticket.status.humanize} to #{to_status.humanize}."
    end
  end
end
