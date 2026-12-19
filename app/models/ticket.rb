class Ticket < ApplicationRecord
  belongs_to :customer, class_name: "User", inverse_of: :tickets
  belongs_to :agent, class_name: "User", optional: true, inverse_of: :assigned_tickets

  enum :priority, { low: "low", medium: "medium", high: "high" }, default: :medium
  enum :status, { open: "open", in_progress: "in_progress", resolved: "resolved" }, default: :open, prefix: true

  has_many :status_changes, dependent: :destroy
  has_many :comments, dependent: :destroy

  # The only allowed forward steps. Anything else is rejected by the service.
  NEXT_STATUS = { "open" => "in_progress", "in_progress" => "resolved" }.freeze

  validates :title, presence: true, length: { maximum: 200 }
  validates :description, presence: true
  validate :customer_must_be_a_customer

  # Customers only see their own tickets; agents see everything.
  scope :visible_to, ->(user) { user.agent? ? all : where(customer_id: user.id) }
  scope :with_status, ->(status) { status.present? && statuses.key?(status) ? where(status: status) : all }
  scope :newest_first, -> { order(created_at: :desc, id: :desc) }

  def next_status
    NEXT_STATUS[status]
  end

  def reopenable_by?(user)
    status_resolved? && user.customer? && customer_id == user.id
  end

  def claimable_by?(user)
    user.agent? && agent_id.nil? && status_open?
  end

  def releasable_by?(user)
    user.agent? && agent_id == user.id && status_open?
  end

  # Atomic claim: a single UPDATE that only matches while nobody owns the ticket.
  # If two agents race, the database lets exactly one UPDATE change a row.
  # Returns true for the winner, false for everyone else.
  def claim_by(agent)
    return false unless agent.agent?

    claimed = Ticket.where(id: id, agent_id: nil, status: "open")
                    .update_all(agent_id: agent.id, updated_at: Time.current)
    reload if claimed == 1
    claimed == 1
  end

  # Only the current agent may give a ticket back, and only before work has started.
  def release_by(agent)
    released = Ticket.where(id: id, agent_id: agent.id, status: "open")
                     .update_all(agent_id: nil, updated_at: Time.current)
    reload if released == 1
    released == 1
  end

  private

  def customer_must_be_a_customer
    errors.add(:customer, "must be a customer") if customer && !customer.customer?
  end
end
