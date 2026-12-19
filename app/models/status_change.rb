# One row per status change: an append-only history ("ledger") of a ticket.
class StatusChange < ApplicationRecord
  belongs_to :ticket
  belongs_to :changed_by, class_name: "User"

  validates :from_status, :to_status, presence: true, inclusion: { in: Ticket.statuses.keys }

  scope :chronological, -> { order(:created_at, :id) }
end
