class TicketsController < ApplicationController
  def index
    @status = params[:status]
    @tickets = Ticket.visible_to(Current.user)
                     .with_status(@status)
                     .includes(:customer, :agent)
                     .newest_first
  end

  def show
    # Scoped lookup: a ticket the user may not see raises RecordNotFound (404).
    @ticket = Ticket.visible_to(Current.user).find(params[:id])
    @status_changes = @ticket.status_changes.includes(:changed_by).chronological
    @comments = @ticket.comments.visible_to(Current.user).includes(:user).chronological
    @comment = Comment.new
  end

  def new
    @ticket = Ticket.new
    @customers = customers_for_form
  end

  def create
    @ticket = Ticket.new(ticket_params)
    @ticket.customer = Current.user.agent? ? User.customer.find_by(id: params.dig(:ticket, :customer_id)) : Current.user

    if @ticket.save
      redirect_to @ticket, notice: "Ticket created."
    else
      @customers = customers_for_form
      render :new, status: :unprocessable_content
    end
  end

  private

  def ticket_params
    params.expect(ticket: [ :title, :description, :priority ])
  end

  def customers_for_form
    User.customer.order(:name) if Current.user.agent?
  end
end
