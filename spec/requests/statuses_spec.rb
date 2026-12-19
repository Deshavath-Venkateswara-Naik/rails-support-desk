require "rails_helper"

RSpec.describe "Changing ticket status", type: :request do
  let(:agent) { create(:agent) }
  let(:other_agent) { create(:agent) }
  let(:customer) { create(:customer) }
  let!(:ticket) { create(:ticket, customer: customer, agent: agent) }

  def change_status(to)
    patch ticket_status_path(ticket), params: { to_status: to }
  end

  it "lets the assigned agent move open to in_progress to resolved, recording history" do
    sign_in_as(agent)

    change_status("in_progress")
    expect(ticket.reload.status).to eq("in_progress")
    change_status("resolved")
    expect(ticket.reload.status).to eq("resolved")

    history = ticket.status_changes.chronological.pluck(:changed_by_id, :from_status, :to_status)
    expect(history).to eq([ [ agent.id, "open", "in_progress" ], [ agent.id, "in_progress", "resolved" ] ])
  end

  it "rejects a skipped step with a clear message and changes nothing" do
    sign_in_as(agent)
    expect { change_status("resolved") }.not_to change(StatusChange, :count)
    expect(ticket.reload.status).to eq("open")
    expect(flash[:alert]).to eq("Cannot move a ticket from Open to Resolved.")
  end

  it "forbids an agent who is not assigned to the ticket" do
    sign_in_as(other_agent)
    change_status("in_progress")
    expect(response).to have_http_status(:forbidden)
    expect(ticket.reload.status).to eq("open")
  end

  it "forbids a customer from changing the status of their own ticket" do
    sign_in_as(customer)
    change_status("in_progress")
    expect(response).to have_http_status(:forbidden)
    expect(ticket.reload.status).to eq("open")
  end

  it "returns 404 for a customer who cannot see the ticket" do
    sign_in_as(create(:customer))
    change_status("in_progress")
    expect(response).to have_http_status(:not_found)
  end

  it "requires sign-in" do
    change_status("in_progress")
    expect(response).to redirect_to(new_session_path)
    expect(ticket.reload.status).to eq("open")
  end

  it "shows the history, with who and when, on the ticket page" do
    sign_in_as(agent)
    change_status("in_progress")
    get ticket_path(ticket)
    expect(response.body).to include("History", agent.name, "Open", "In progress")
  end
end
