class StatusesController < ApplicationController
  before_action :set_ticket

  # PATCH /tickets/:ticket_id/status
  def update
    Tickets::ChangeStatus.new.call(ticket: @ticket, actor: Current.user, to_status: params[:to_status])
    redirect_to @ticket, notice: "Status changed to #{@ticket.status.humanize}."
  rescue Tickets::ChangeStatus::NotAllowed => e
    render plain: e.message, status: :forbidden
  rescue Tickets::ChangeStatus::InvalidTransition => e
    redirect_to @ticket, alert: e.message
  end

  private

  def set_ticket
    @ticket = Ticket.visible_to(Current.user).find(params[:ticket_id])
  end
end
