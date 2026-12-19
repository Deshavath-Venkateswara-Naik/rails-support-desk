require "rails_helper"

RSpec.describe Tickets::ChangeStatus do
  subject(:service) { described_class.new }

  let(:agent) { create(:agent) }
  let(:ticket) { create(:ticket, :assigned, agent: agent) }

  describe "valid changes" do
    it "moves open to in_progress and records history" do
      expect {
        service.call(ticket: ticket, actor: agent, to_status: "in_progress")
      }.to change(StatusChange, :count).by(1)

      expect(ticket.reload.status).to eq("in_progress")
      change = ticket.status_changes.last
      expect(change).to have_attributes(changed_by: agent, from_status: "open", to_status: "in_progress")
      expect(change.created_at).to be_within(5.seconds).of(Time.current)
    end

    it "moves in_progress to resolved" do
      ticket.update!(status: :in_progress)
      service.call(ticket: ticket, actor: agent, to_status: :resolved)
      expect(ticket.reload.status).to eq("resolved")
      expect(ticket.status_changes.last).to have_attributes(from_status: "in_progress", to_status: "resolved")
    end
  end

  describe "reopening" do
    let(:resolved) { create(:ticket, :resolved) }

    it "lets the ticket's customer reopen a resolved ticket and keeps the agent" do
      expect {
        service.call(ticket: resolved, actor: resolved.customer, to_status: "open")
      }.to change(StatusChange, :count).by(1)

      expect(resolved.reload).to have_attributes(status: "open", agent_id: resolved.agent_id)
      expect(resolved.status_changes.last).to have_attributes(
        changed_by: resolved.customer, from_status: "resolved", to_status: "open"
      )
    end

    it "rejects another customer" do
      expect { service.call(ticket: resolved, actor: create(:customer), to_status: "open") }
        .to raise_error(Tickets::ChangeStatus::NotAllowed)
      expect(resolved.reload.status).to eq("resolved")
    end

    it "rejects an agent reopening" do
      expect { service.call(ticket: resolved, actor: resolved.agent, to_status: "open") }
        .to raise_error(Tickets::ChangeStatus::NotAllowed)
    end

    it "rejects reopening a ticket that is not resolved" do
      open_ticket = create(:ticket)
      expect { service.call(ticket: open_ticket, actor: open_ticket.customer, to_status: "open") }
        .to raise_error(Tickets::ChangeStatus::InvalidTransition)

      working = create(:ticket, :in_progress)
      expect { service.call(ticket: working, actor: working.customer, to_status: "open") }
        .to raise_error(Tickets::ChangeStatus::InvalidTransition)
    end
  end

  describe "invalid changes" do
    it "rejects skipping a step (open to resolved)" do
      expect {
        expect { service.call(ticket: ticket, actor: agent, to_status: "resolved") }
          .to raise_error(Tickets::ChangeStatus::InvalidTransition)
      }.not_to change(StatusChange, :count)
      expect(ticket.reload.status).to eq("open")
    end

    it "rejects going backwards" do
      ticket.update!(status: :in_progress)
      expect { service.call(ticket: ticket, actor: agent, to_status: "open") }
        .to raise_error(Tickets::ChangeStatus::InvalidTransition)
    end

    it "rejects an unknown status" do
      expect { service.call(ticket: ticket, actor: agent, to_status: "bogus") }
        .to raise_error(Tickets::ChangeStatus::InvalidTransition)
    end

    it "rejects an agent who is not assigned to the ticket" do
      other = create(:agent)
      expect { service.call(ticket: ticket, actor: other, to_status: "in_progress") }
        .to raise_error(Tickets::ChangeStatus::NotAllowed)
      expect(ticket.reload.status).to eq("open")
    end

    it "rejects a customer, even the ticket's owner" do
      expect { service.call(ticket: ticket, actor: ticket.customer, to_status: "in_progress") }
        .to raise_error(Tickets::ChangeStatus::NotAllowed)
    end

    it "rejects a change on a resolved ticket" do
      ticket.update!(status: :resolved)
      expect { service.call(ticket: ticket, actor: agent, to_status: "resolved") }
        .to raise_error(Tickets::ChangeStatus::InvalidTransition)
    end
  end

  describe "transaction" do
    it "rolls back the status if the history record cannot be saved" do
      allow_any_instance_of(StatusChange).to receive(:save!).and_raise(ActiveRecord::RecordInvalid)

      expect { service.call(ticket: ticket, actor: agent, to_status: "in_progress") }
        .to raise_error(ActiveRecord::RecordInvalid)
      expect(ticket.reload.status).to eq("open")
      expect(StatusChange.count).to eq(0)
    end

    it "uses the fresh database status, not a stale copy" do
      stale = Ticket.find(ticket.id)
      service.call(ticket: ticket, actor: agent, to_status: "in_progress")

      # The stale copy still says "open", but the database says "in_progress".
      expect { service.call(ticket: stale, actor: agent, to_status: "in_progress") }
        .to raise_error(Tickets::ChangeStatus::InvalidTransition)
      expect(StatusChange.count).to eq(1)
    end
  end
end
