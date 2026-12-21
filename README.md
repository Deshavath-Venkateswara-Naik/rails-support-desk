# Support Desk

A small support-ticket app in Ruby on Rails. Customers report problems; agents claim them and work them to resolved.

Stack: Rails 8, PostgreSQL, server-rendered views (ERB), Rails' built-in authentication generator, RSpec + FactoryBot.

## Setup

Requires Ruby 4.0 and a running PostgreSQL where your OS user can create databases.

```bash
bundle install
bin/rails db:create db:migrate db:seed
bin/rails server        # http://localhost:3000
```

`db:seed` is safe to run more than once.

## Run the tests

```bash
bundle exec rspec
```

## Sample logins (password for all: `password123`)

| Role | Email |
|---|---|
| Customer | customer1@example.com |
| Customer | customer2@example.com |
| Agent | agent1@example.com |
| Agent | agent2@example.com |

Seeds create 2 customers, 2 agents, 21 tickets (with status history) and some comments, including internal ones.

## Features

- Sign in / sign out (no sign-up page; users are seeded). Each user has one role: customer or agent.
- Customers create tickets (title, description, priority) and see only their own. Agents see all tickets but cannot create them.
- Ticket list shows customer and assigned agent, with a status filter.
- Agents claim unassigned tickets. The assigned agent moves a ticket open -> in progress -> resolved. Skipped steps are rejected.
- Every status change is recorded (who, when, old and new status) and shown on the ticket page.
- Customers can reopen a resolved ticket.
- The ticket's customer and any agent can comment. Agents can mark a comment internal; customers never see those.

## Where things are

| Concern | File |
|---|---|
| Routes | `config/routes.rb` |
| Visibility rules and claiming | `app/models/ticket.rb` |
| Status changes (one public method `call`) | `app/services/tickets/change_status.rb` |
| Internal-comment filtering | `app/models/comment.rb` (`visible_to`) |
| Database constraints | `db/migrate/`, `db/schema.rb` |

## Assumptions

- Only seeded users exist; there is no sign-up page.
- Only customers create tickets (confirmed by the reviewer). Agents work on tickets but cannot create them.
- The assigned agent can release a ticket, but nobody can assign it directly to another agent (confirmed by the reviewer).
- A customer who requests another customer's ticket gets a 404, not a 403, so ticket ids are not revealed.
- Claiming is a single atomic `UPDATE ... WHERE agent_id IS NULL`, so if two agents race exactly one wins and the other sees "already claimed".
- Claiming does not change the status; the ticket stays Open until the assigned agent moves it to In progress.
- An agent can release (unassign) their own ticket only while it is still Open.
- Status steps are strictly open -> in progress -> resolved, and only the assigned agent can take them. Customers cannot change status, except to reopen.
- Reopening: only the ticket's own customer, only from Resolved, immediately. It goes back to Open and keeps the assigned agent.
- A database check constraint requires an agent on any ticket that is not Open.
- A customer's attempt to mark a comment internal is ignored by the controller and rejected by the model.

## More

- [Design](docs/DESIGN.md)
- [Decision log](docs/DECISION_LOG.md)
- [Learning notes](docs/LEARNING_NOTES.md)
