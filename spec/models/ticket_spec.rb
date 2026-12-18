require "rails_helper"

RSpec.describe Ticket, type: :model do
  it "is valid with a title, description and customer" do
    expect(build(:ticket)).to be_valid
  end

  it "requires a title" do
    expect(build(:ticket, title: "")).not_to be_valid
  end

  it "requires a description" do
    expect(build(:ticket, description: "")).not_to be_valid
  end

  it "must belong to a customer, not an agent" do
    expect(build(:ticket, customer: create(:agent))).not_to be_valid
  end

  describe ".visible_to" do
    let(:alice) { create(:customer) }
    let(:agent) { create(:agent) }
    let!(:mine) { create(:ticket, customer: alice) }
    let!(:theirs) { create(:ticket) }

    it "limits customers to their own tickets" do
      expect(Ticket.visible_to(alice)).to contain_exactly(mine)
    end

    it "gives agents every ticket" do
      expect(Ticket.visible_to(agent)).to contain_exactly(mine, theirs)
    end
  end

  describe ".with_status" do
    let!(:open_ticket) { create(:ticket) }
    let!(:resolved) { create(:ticket, status: :resolved) }

    it "filters by a valid status" do
      expect(Ticket.with_status("resolved")).to contain_exactly(resolved)
    end

    it "ignores a blank or unknown status" do
      expect(Ticket.with_status("bogus")).to contain_exactly(open_ticket, resolved)
      expect(Ticket.with_status("")).to contain_exactly(open_ticket, resolved)
    end
  end
end
