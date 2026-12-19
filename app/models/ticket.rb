class Ticket < ApplicationRecord
  belongs_to :customer, class_name: "User", inverse_of: :tickets
  belongs_to :agent, class_name: "User", optional: true, inverse_of: :assigned_tickets

  enum :priority, { low: "low", medium: "medium", high: "high" }, default: :medium
  enum :status, { open: "open", in_progress: "in_progress", resolved: "resolved" }, default: :open, prefix: true

  validates :title, presence: true, length: { maximum: 200 }
  validates :description, presence: true
  validate :customer_must_be_a_customer

  # Customers only see their own tickets; agents see everything.
  scope :visible_to, ->(user) { user.agent? ? all : where(customer_id: user.id) }
  scope :with_status, ->(status) { status.present? && statuses.key?(status) ? where(status: status) : all }
  scope :newest_first, -> { order(created_at: :desc, id: :desc) }

  private

  def customer_must_be_a_customer
    errors.add(:customer, "must be a customer") if customer && !customer.customer?
  end
end
