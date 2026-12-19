# Decision log

## 1. Claiming a ticket: one atomic UPDATE
- **Chosen:** `UPDATE tickets SET agent_id = ? WHERE id = ? AND agent_id IS NULL AND status = 'open'`, and check how many rows changed. One row means this agent won; zero means someone else did.
- **Rejected:** load the ticket, check `agent_id.nil?` in Ruby, then save. Two agents can both pass the check before either saves, so both would "win" and the last one would silently overwrite the first.
- **Also considered:** optimistic locking (`lock_version`) and `with_lock`. Both work, but the single guarded UPDATE is the smallest change and the database itself decides the winner.
- **Why:** the race is decided in one statement, so it cannot be wrong however the requests interleave.

## 2. Status changes: a service object with a transaction, not model callbacks
- **Chosen:** `Tickets::ChangeStatus#call(ticket:, actor:, to_status:)`. It locks the row, checks the step and the person, then saves the new status and the history row in one transaction.
- **Rejected:** an `after_update` callback on `Ticket` that writes the history. A callback does not know who made the change, and it also fires for changes that should not count (seeds, console fixes), so history could be wrong or missing.
- **Why:** the rules (who, which step) live in one place, the actor is passed in explicitly, and either both rows are saved or neither is. The row lock stops two simultaneous changes from both succeeding.

## 3. Permissions: scoped queries and 404, not a policy gem or 403
- **Chosen:** `Ticket.visible_to(user)` and `Comment.visible_to(user)` are model scopes. Controllers look tickets up through the scope, so a ticket the user may not see raises `RecordNotFound` (404). Role checks that are not about visibility (claiming, status) use `head :forbidden` or the service's `NotAllowed`.
- **Rejected:** (a) checking `ticket.customer == current_user` and returning 403, which confirms that the ticket exists; (b) adding Pundit, which is more machinery than 2 roles need.
- **Why:** it is hard to forget the check, because the data is filtered at the query. Internal comments work the same way, so they cannot leak by adding a new view.
