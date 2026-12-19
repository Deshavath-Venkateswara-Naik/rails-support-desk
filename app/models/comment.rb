class Comment < ApplicationRecord
  belongs_to :ticket
  belongs_to :user

  validates :body, presence: true
  validate :only_agents_can_be_internal

  # Customers never see internal comments. Every place that lists comments
  # must go through this scope.
  scope :visible_to, ->(user) { user.agent? ? all : where(internal: false) }
  scope :chronological, -> { order(:created_at, :id) }

  private

  def only_agents_can_be_internal
    errors.add(:internal, "can only be set by an agent") if internal? && user && !user.agent?
  end
end
