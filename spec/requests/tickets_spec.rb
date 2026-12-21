require "rails_helper"

RSpec.describe "Tickets", type: :request do
  let(:alice) { create(:customer, name: "Alice") }
  let(:bob) { create(:customer, name: "Bob") }
  let(:agent) { create(:agent) }
  let!(:alice_ticket) { create(:ticket, customer: alice, title: "Alice problem") }
  let!(:bob_ticket) { create(:ticket, customer: bob, title: "Bob problem") }

  describe "GET /tickets" do
    it "shows a customer only their own tickets" do
      sign_in_as(alice)
      get tickets_path
      expect(response.body).to include("Alice problem")
      expect(response.body).not_to include("Bob problem")
    end

    it "shows an agent all tickets with customer and agent names" do
      alice_ticket.update!(agent: agent, status: :in_progress)
      sign_in_as(agent)
      get tickets_path
      expect(response.body).to include("Alice problem", "Bob problem", "Alice", agent.name, "Unassigned")
    end

    it "filters by status" do
      alice_ticket.update!(agent: agent, status: :in_progress)
      sign_in_as(agent)
      get tickets_path, params: { status: "in_progress" }
      expect(response.body).to include("Alice problem")
      expect(response.body).not_to include("Bob problem")
    end

    it "avoids N+1 queries: user lookups do not grow with the number of tickets" do
      sign_in_as(agent)
      count_user_queries = lambda do
        queries = []
        counter = ->(*, payload) { queries << payload[:sql] if payload[:sql].match?(/FROM "users"/) }
        ActiveSupport::Notifications.subscribed(counter, "sql.active_record") { get tickets_path }
        queries.size
      end

      create(:ticket, :in_progress, customer: alice, agent: agent)
      few = count_user_queries.call
      create_list(:ticket, 5, :in_progress, customer: bob, agent: agent)
      many = count_user_queries.call

      expect(many).to eq(few)
    end
  end

  describe "GET /tickets/:id" do
    it "lets a customer open their own ticket" do
      sign_in_as(alice)
      get ticket_path(alice_ticket)
      expect(response).to have_http_status(:ok)
    end

    it "returns 404 when a customer opens someone else's ticket" do
      sign_in_as(alice)
      get ticket_path(bob_ticket)
      expect(response).to have_http_status(:not_found)
    end

    it "lets an agent open any ticket" do
      sign_in_as(agent)
      get ticket_path(bob_ticket)
      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /tickets" do
    let(:valid) { { ticket: { title: "Help", description: "Broken", priority: "high" } } }

    it "creates a ticket owned by the signed-in customer" do
      sign_in_as(alice)
      expect { post tickets_path, params: valid }.to change(Ticket, :count).by(1)
      ticket = Ticket.last
      expect(ticket.customer).to eq(alice)
      expect(ticket.status).to eq("open")
      expect(response).to redirect_to(ticket_path(ticket))
    end

    it "ignores a customer_id a customer tries to submit for someone else" do
      sign_in_as(alice)
      post tickets_path, params: { ticket: valid[:ticket].merge(customer_id: bob.id) }
      expect(Ticket.last.customer).to eq(alice)
    end

    it "rejects a blank title" do
      sign_in_as(alice)
      expect {
        post tickets_path, params: { ticket: valid[:ticket].merge(title: "") }
      }.not_to change(Ticket, :count)
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "forbids an agent from creating a ticket, even for a customer" do
      sign_in_as(agent)
      expect {
        post tickets_path, params: { ticket: valid[:ticket].merge(customer_id: bob.id) }
      }.not_to change(Ticket, :count)
      expect(response).to have_http_status(:forbidden)
    end

    it "forbids an agent from opening the new-ticket form" do
      sign_in_as(agent)
      get new_ticket_path
      expect(response).to have_http_status(:forbidden)
    end

    it "does not show agents a New ticket button" do
      sign_in_as(agent)
      get tickets_path
      expect(response.body).not_to include("New ticket")
    end

    it "requires sign-in" do
      expect { post tickets_path, params: valid }.not_to change(Ticket, :count)
      expect(response).to redirect_to(new_session_path)
    end
  end
end
