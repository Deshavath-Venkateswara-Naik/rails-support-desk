# Support Desk: One-Page Design (DRAFT, rewrite in your own words)

Customers report problems as tickets. Agents claim them and work them to resolved.

## Tables and relationships

| Table | Columns | Constraints |
|---|---|---|
| users | email_address, password_digest, name, role (customer/agent) | email unique; role `null: false`, default customer |
| tickets | title, description, priority (low/medium/high), status (open/in_progress/resolved), customer_id, agent_id | customer_id FK `null: false`; agent_id FK nullable; title/description `null: false`; index on status, customer_id, agent_id |
| status_changes | ticket_id, changed_by_id (user), from_status, to_status, created_at | all FKs and statuses `null: false`; index on ticket_id |
| comments | ticket_id, user_id, body, internal (boolean) | FKs `null: false`; internal default false; index on ticket_id |

Associations:
- A User has many tickets (as customer) and many assigned tickets (as agent).
- A Ticket belongs to a customer and optionally to an agent. It has many status_changes and many comments.
- A Comment belongs to a ticket and a user.

## Status flow

open -> in_progress -> resolved (agent assigned to the ticket only).
resolved -> open (customer who owns the ticket reopens it).
Any other jump (e.g. open -> resolved) is rejected by the server.

## Permission rules (enforced in controllers/services, not only in views)

| Action | Customer | Agent |
|---|---|---|
| See ticket list | own tickets only | all tickets |
| Open a ticket | own only (others get 404) | any |
| Create ticket | yes (for themselves) | no (only customers create tickets) |
| Claim ticket | no | yes, only if unassigned |
| Release (unassign) claim | no | only the assigned agent; then any agent can claim it |
| Change status forward | no | only the assigned agent |
| Reopen | own resolved ticket | no |
| Comment | on own ticket | on any ticket |
| See internal comments | never | yes |
| Mark comment internal | no | yes |

## Key technical decisions
- **Claiming race:** one atomic `UPDATE tickets SET agent_id = ? WHERE id = ? AND agent_id IS NULL`. If 0 rows change, someone else won, so show "Already claimed".
- **Status changes:** `Tickets::ChangeStatus.call(ticket:, actor:, to_status:)`. It validates the transition and saves the status and history row in one transaction.
- **Scopes:** `Ticket.visible_to(user)`, `Ticket.with_status(status)`, `Comment.visible_to(user)`. The list uses `includes(:customer, :agent)` to avoid N+1.

## Reviewer answers
1. Can an agent unassign or reassign a ticket after claiming? The assigned agent can release it, but nobody can assign it straight to another agent.
2. Can agents create tickets on behalf of customers? No. Only customers create tickets.
