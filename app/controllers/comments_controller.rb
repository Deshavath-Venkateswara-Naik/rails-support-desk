class CommentsController < ApplicationController
  before_action :set_ticket

  # POST /tickets/:ticket_id/comments
  def create
    @comment = @ticket.comments.new(body: params.dig(:comment, :body), user: Current.user)
    # Only agents may mark a comment internal; for customers the flag is ignored.
    @comment.internal = ActiveModel::Type::Boolean.new.cast(params.dig(:comment, :internal)) || false if Current.user.agent?

    if @comment.save
      redirect_to @ticket, notice: "Comment added."
    else
      redirect_to @ticket, alert: @comment.errors.full_messages.to_sentence
    end
  end

  private

  # Customers can only reach their own tickets (404 otherwise); agents reach all.
  def set_ticket
    @ticket = Ticket.visible_to(Current.user).find(params[:ticket_id])
  end
end
