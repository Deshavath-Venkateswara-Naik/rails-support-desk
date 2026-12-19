# Idempotent: safe to run more than once (rails db:seed).
PASSWORD = "password123"

def seed_user(email, name, role)
  User.find_or_create_by!(email_address: email) do |u|
    u.name = name
    u.role = role
    u.password = PASSWORD
  end
end

customers = [
  seed_user("customer1@example.com", "Alice Customer", "customer"),
  seed_user("customer2@example.com", "Bob Customer", "customer")
]
agents = [
  seed_user("agent1@example.com", "Carol Agent", "agent"),
  seed_user("agent2@example.com", "Dave Agent", "agent")
]

if Ticket.none?
  titles = [
    "Cannot log in", "Password reset email missing", "Invoice shows wrong amount",
    "App crashes on startup", "Slow dashboard loading", "Cannot upload profile photo",
    "Wrong shipping address", "Refund not received", "Two-factor code not arriving",
    "Export to CSV fails", "Notification emails duplicated", "Dark mode text unreadable",
    "Cannot change my plan", "Search returns no results", "Account locked",
    "Page shows 500 error", "Mobile layout broken", "Cannot delete old data",
    "Subscription charged twice", "Feature request: bulk edit", "Typo on pricing page"
  ]
  priorities = %w[low medium high]
  # Status is only valid with an agent: open tickets are unassigned.
  statuses = %w[open open open in_progress resolved]

  titles.each_with_index do |title, i|
    status = statuses[i % statuses.size]
    Ticket.create!(
      title: title,
      description: "#{title}. Steps to reproduce and details provided by the customer.",
      priority: priorities[i % 3],
      status: status,
      customer: customers[i % 2],
      agent: status == "open" ? nil : agents[i % 2]
    )
  end
end

# History for seeded tickets that are past "open" (safe to run repeatedly).
Ticket.where.not(status: "open").includes(:agent).find_each do |ticket|
  next if ticket.status_changes.exists?

  steps = [ %w[open in_progress] ]
  steps << %w[in_progress resolved] if ticket.status_resolved?
  steps.each_with_index do |(from, to), i|
    ticket.status_changes.create!(changed_by: ticket.agent, from_status: from, to_status: to,
                                  created_at: ticket.created_at + (i + 1).hours)
  end
end

# A few comments, including internal agent notes (safe to run repeatedly).
Ticket.where.not(agent_id: nil).limit(6).each do |ticket|
  next if ticket.comments.exists?

  ticket.comments.create!(user: ticket.customer, body: "Any update on this? It is blocking my work.")
  ticket.comments.create!(user: ticket.agent, body: "Thanks for reporting. I am looking into it now.")
  ticket.comments.create!(user: ticket.agent, internal: true, body: "Internal: check the logs before replying again.")
end

puts "Seeded #{User.customer.count} customers, #{User.agent.count} agents, #{Ticket.count} tickets."
