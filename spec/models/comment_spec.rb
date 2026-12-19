require "rails_helper"

RSpec.describe Comment, type: :model do
  it "requires a body" do
    expect(build(:comment, body: "")).not_to be_valid
  end

  it "lets an agent mark a comment internal" do
    expect(build(:comment, internal: true)).to be_valid
  end

  it "does not let a customer mark a comment internal" do
    comment = build(:comment, user: create(:customer), internal: true)
    expect(comment).not_to be_valid
    expect(comment.errors[:internal]).to be_present
  end

  describe ".visible_to" do
    let(:ticket) { create(:ticket) }
    let!(:public_note) { create(:comment, ticket: ticket) }
    let!(:internal_note) { create(:comment, ticket: ticket, internal: true) }

    it "hides internal comments from customers" do
      expect(Comment.visible_to(ticket.customer)).to contain_exactly(public_note)
    end

    it "shows every comment to agents" do
      expect(Comment.visible_to(create(:agent))).to contain_exactly(public_note, internal_note)
    end
  end
end
