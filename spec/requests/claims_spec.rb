require "rails_helper"

RSpec.describe "Claiming tickets", type: :request do
  let(:agent1) { create(:agent, name: "Agent One") }
  let(:agent2) { create(:agent, name: "Agent Two") }
  let(:customer) { create(:customer) }
  let!(:ticket) { create(:ticket, customer: customer) }

  describe "POST /tickets/:id/claim" do
    it "lets an agent claim an unassigned ticket" do
      sign_in_as(agent1)
      post ticket_claim_path(ticket)
      expect(ticket.reload.agent).to eq(agent1)
      expect(response).to redirect_to(ticket_path(ticket))
    end

    it "lets only one of two agents claim the same ticket" do
      sign_in_as(agent1)
      post ticket_claim_path(ticket)

      delete session_path
      sign_in_as(agent2)
      post ticket_claim_path(ticket)

      expect(ticket.reload.agent).to eq(agent1)
      expect(flash[:alert]).to eq("This ticket was already claimed by another agent.")
    end

    it "rejects a claim when the agent's copy of the ticket was stale (race)" do
      stale = Ticket.find(ticket.id) # agent2 loaded the page while it was still free
      expect(ticket.claim_by(agent1)).to be(true)
      expect(stale.agent_id).to be_nil
      expect(stale.claim_by(agent2)).to be(false)
      expect(ticket.reload.agent).to eq(agent1)
    end

    it "forbids customers from claiming" do
      sign_in_as(customer)
      post ticket_claim_path(ticket)
      expect(response).to have_http_status(:forbidden)
      expect(ticket.reload.agent).to be_nil
    end

    it "requires sign-in" do
      post ticket_claim_path(ticket)
      expect(response).to redirect_to(new_session_path)
    end

    it "does not claim a ticket that is no longer open" do
      done = create(:ticket, :resolved)
      sign_in_as(agent1)
      post ticket_claim_path(done)
      expect(done.reload.agent).not_to eq(agent1)
    end
  end

  describe "DELETE /tickets/:id/claim" do
    it "lets the assigned agent release an open ticket" do
      ticket.update!(agent: agent1)
      sign_in_as(agent1)
      delete ticket_claim_path(ticket)
      expect(ticket.reload.agent).to be_nil
    end

    it "does not let another agent release it" do
      ticket.update!(agent: agent1)
      sign_in_as(agent2)
      delete ticket_claim_path(ticket)
      expect(ticket.reload.agent).to eq(agent1)
      expect(flash[:alert]).to be_present
    end

    it "does not release a ticket that is already in progress" do
      work = create(:ticket, :in_progress, agent: agent1)
      sign_in_as(agent1)
      delete ticket_claim_path(work)
      expect(work.reload.agent).to eq(agent1)
    end
  end
end
