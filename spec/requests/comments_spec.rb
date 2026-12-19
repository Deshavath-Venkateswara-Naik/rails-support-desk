require "rails_helper"

RSpec.describe "Comments", type: :request do
  let(:customer) { create(:customer) }
  let(:other_customer) { create(:customer) }
  let(:agent) { create(:agent) }
  let!(:ticket) { create(:ticket, customer: customer) }

  def add_comment(attrs)
    post ticket_comments_path(ticket), params: { comment: attrs }
  end

  describe "POST /tickets/:id/comments" do
    it "lets the ticket's customer comment" do
      sign_in_as(customer)
      expect { add_comment(body: "Still broken") }.to change(ticket.comments, :count).by(1)
      expect(ticket.comments.last).to have_attributes(user: customer, internal: false)
    end

    it "lets any agent comment, even one not assigned to the ticket" do
      sign_in_as(agent)
      expect { add_comment(body: "Looking at it") }.to change(ticket.comments, :count).by(1)
    end

    it "lets an agent mark a comment internal" do
      sign_in_as(agent)
      add_comment(body: "Check the logs", internal: "1")
      expect(ticket.comments.last).to be_internal
    end

    it "ignores the internal flag when a customer sends it" do
      sign_in_as(customer)
      add_comment(body: "Sneaky", internal: "1")
      expect(ticket.comments.last).not_to be_internal
    end

    it "rejects a blank comment" do
      sign_in_as(customer)
      expect { add_comment(body: "  ") }.not_to change(Comment, :count)
      expect(flash[:alert]).to include("Body")
    end

    it "returns 404 when another customer tries to comment" do
      sign_in_as(other_customer)
      expect { add_comment(body: "Not mine") }.not_to change(Comment, :count)
      expect(response).to have_http_status(:not_found)
    end

    it "requires sign-in" do
      expect { add_comment(body: "Anonymous") }.not_to change(Comment, :count)
      expect(response).to redirect_to(new_session_path)
    end
  end

  describe "internal comments on the ticket page" do
    before do
      create(:comment, ticket: ticket, user: agent, body: "Public reply for the customer")
      create(:comment, ticket: ticket, user: agent, body: "SECRET internal note", internal: true)
    end

    it "never shows internal comments to the customer" do
      sign_in_as(customer)
      get ticket_path(ticket)
      expect(response.body).to include("Public reply for the customer")
      expect(response.body).not_to include("SECRET internal note")
    end

    it "shows internal comments to agents" do
      sign_in_as(agent)
      get ticket_path(ticket)
      expect(response.body).to include("Public reply for the customer", "SECRET internal note")
    end

    it "does not offer the internal checkbox to customers" do
      sign_in_as(customer)
      get ticket_path(ticket)
      expect(response.body).not_to include("comment[internal]")
    end

    it "does not leak the internal comment anywhere else for the customer" do
      sign_in_as(customer)
      get tickets_path
      expect(response.body).not_to include("SECRET internal note")
    end
  end
end
