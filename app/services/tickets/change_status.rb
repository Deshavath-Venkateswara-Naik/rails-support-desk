module Tickets
  # Moves a ticket to a new status and records who did it, in one transaction.
  #
  #   Tickets::ChangeStatus.new.call(ticket: ticket, actor: agent, to_status: "in_progress")
  #
  # Allowed changes:
  #   open -> in_progress -> resolved   only by the assigned agent
  #   resolved -> open (reopen)         only by the ticket's own customer
  class ChangeStatus
    class Error < StandardError; end
    class NotAllowed < Error; end        # wrong person (permission problem)
    class InvalidTransition < Error; end # wrong step (e.g. open -> resolved)

    def call(ticket:, actor:, to_status:)
      to_status = to_status.to_s

      ticket.transaction do
        # Lock the row and re-read it, so two simultaneous changes cannot both win.
        ticket.lock!

        kind = transition_kind(ticket, to_status)
        authorize!(kind, ticket, actor)

        from_status = ticket.status
        ticket.update!(status: to_status)
        ticket.status_changes.create!(changed_by: actor, from_status: from_status, to_status: to_status)
      end

      ticket
    end

    private

    def transition_kind(ticket, to_status)
      return :forward if Ticket::NEXT_STATUS[ticket.status] == to_status
      return :reopen if ticket.status_resolved? && to_status == "open"

      raise InvalidTransition, "Cannot move a ticket from #{ticket.status.humanize} to #{to_status.humanize}."
    end

    def authorize!(kind, ticket, actor)
      case kind
      when :forward
        return if actor.agent? && ticket.agent_id == actor.id

        raise NotAllowed, "Only the assigned agent can change this ticket's status."
      when :reopen
        return if ticket.reopenable_by?(actor)

        raise NotAllowed, "Only the ticket's customer can reopen it."
      end
    end
  end
end
