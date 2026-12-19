# Support Desk

A small support-ticket app in Ruby on Rails. Customers report problems; agents work through them.

Stack: Rails 8, PostgreSQL, server-rendered views, Rails' built-in authentication generator, RSpec + FactoryBot.

## Setup

```bash
bundle install
bin/rails db:create db:migrate db:seed
bin/rails server        # http://localhost:3000
```

Requires Ruby 4.0 and a running PostgreSQL where your OS user can create databases.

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

Seeds create 2 customers, 2 agents and 21 tickets.

## Assumptions

- Only the seeded users exist; there is no sign-up page.
- Agents can create tickets on behalf of a chosen customer (question sent to reviewer; working assumption is yes).
- Customers can only open their own tickets; anything else returns 404 (not 403) so ticket ids are not revealed.
- Claiming is a single atomic `UPDATE ... WHERE agent_id IS NULL`, so if two agents race, exactly one wins and the other sees "already claimed".
- Claiming does not change the status; the ticket stays Open until the assigned agent moves it to In progress.
- An agent can release (unassign) their own ticket only while it is still Open. Once work has started, a ticket must keep its agent.
- Status steps are strictly open -> in progress -> resolved, and only the assigned agent can take them. Customers cannot change status.
- A database check constraint requires an agent on any ticket that is not Open.

Design: see [docs/DESIGN.md](docs/DESIGN.md).
