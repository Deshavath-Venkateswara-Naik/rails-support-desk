# PR 1 walkthrough: sign-in, roles and tickets (10 minutes)

## 1. What this PR does (1 min)
Adds sign-in, a customer/agent role, ticket creation, and the rule that customers see only their own tickets while agents see all. The rule is enforced on the server.

## 2. Trace `GET /tickets` (4 min)
1. **Route**, `config/routes.rb`: `resources :tickets` maps `GET /tickets` to `TicketsController#index`. The root path points to the same action.
2. **Sign-in check**, `app/controllers/concerns/authentication.rb`: a `before_action` runs before every action. With no session cookie it redirects to the sign-in page.
3. **Controller**, `app/controllers/tickets_controller.rb`: `index` is thin. It builds one query and hands it to the view.
4. **Model scopes**, `app/models/ticket.rb`:
   - `visible_to(user)` returns everything for an agent, and `where(customer_id: user.id)` for a customer.
   - `with_status` filters by status.
   - `includes(:customer, :agent)` loads names in 2 extra queries instead of one per row (avoids N+1).
5. **Database**: PostgreSQL runs the query. The index on `status` supports the filter.
6. **View**, `app/views/tickets/index.html.erb`: ERB renders each row (customer, agent or "Unassigned", status). The HTML goes back to the browser.

## 3. Permissions (2 min)
- `show` looks the ticket up with `Ticket.visible_to(Current.user).find(id)`. Someone else's ticket raises `RecordNotFound`, which becomes a **404**.
- 404, not 403, because 403 would confirm the ticket exists.
- `create`: a customer's `customer_id` is forced to the signed-in user, and a submitted one is ignored. An agent's chosen customer must be a real customer.
- Hiding a button is not security. The checks live in the controller and model, so a hand-made request still fails.

## 4. Data integrity (1 min)
Migrations in `db/migrate/`:
- Foreign keys on `customer_id` and `agent_id`.
- `null: false` on required columns.
- Check constraints on status, priority and role.
- An index on `status`.
- Model validations give friendly errors. The database constraints are the last line of defence.

## 5. Tests (1 min)
`spec/requests/tickets_spec.rb`, run with `bundle exec rspec` (25 examples).
- Failure cases: a customer opening someone else's ticket (404), a blank title (rejected), an agent creating a ticket for a non-customer.
- A spec checks that user queries do not grow when the list has more tickets.

## 6. Open items (1 min)
- Claiming, status changes and history come in the next PR.
- Agents creating tickets for customers is an assumption, pending the reviewer's answer.

## Questions to prepare for
- **Why `Current.user`?** It is a per-request holder for the signed-in user.
- **What does `before_action` do?** It runs a method before each action, like Express middleware.
- **Why `params.expect`?** Strong parameters: only the listed fields are accepted.
- **Duplicate emails?** The unique index and the model validation both block them.
