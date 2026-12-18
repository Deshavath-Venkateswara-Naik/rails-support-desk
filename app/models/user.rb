class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :tickets, foreign_key: :customer_id, inverse_of: :customer, dependent: :restrict_with_error
  has_many :assigned_tickets, class_name: "Ticket", foreign_key: :agent_id, inverse_of: :agent, dependent: :restrict_with_error

  enum :role, { customer: "customer", agent: "agent" }, default: :customer

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :name, presence: true
  validates :email_address, presence: true, uniqueness: true
end
