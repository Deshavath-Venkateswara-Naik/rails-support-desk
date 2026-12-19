class ClaimsController < ApplicationController
  before_action :require_agent
  before_action :set_ticket

  # POST /tickets/:ticket_id/claim
  def create
    if @ticket.claim_by(Current.user)
      redirect_to @ticket, notice: "You claimed this ticket."
    else
      redirect_to @ticket, alert: "This ticket was already claimed by another agent."
    end
  end

  # DELETE /tickets/:ticket_id/claim
  def destroy
    if @ticket.release_by(Current.user)
      redirect_to @ticket, notice: "You released this ticket."
    else
      redirect_to @ticket, alert: "You can only release your own ticket before work has started."
    end
  end

  private

  def set_ticket
    @ticket = Ticket.visible_to(Current.user).find(params[:ticket_id])
  end
end
