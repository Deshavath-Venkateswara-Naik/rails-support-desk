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

Design: see [docs/DESIGN.md](docs/DESIGN.md).
