# Learning notes

## What was new
- Rails conventions: routes -> controller -> model -> view, and that `resources` gives RESTful routes for free.
- Migrations as the source of truth for the database, and using constraints (`null: false`, foreign keys, check constraints) as a second layer behind validations.
- Scopes and `includes`, and how to prove there is no N+1 problem with a spec.
- Locking and atomic updates for concurrency, and service objects with a transaction.

## A problem I got stuck on
- I generated the app with `--skip-git`, which also skipped Rails' `.gitignore`. My first commit included `config/master.key` and the `log/` and `tmp/` files. I noticed before pushing, wrote a proper `.gitignore`, untracked those files and redid the commit. Lesson: check `git status` before the first commit of a new app.
- Smaller ones: a rollback test passed for the wrong reason (I stubbed something that did nothing), and a `NOT NULL` constraint caught a bug when an unticked checkbox sent `nil`. The database constraint did its job.

## Resources
- Rails Guides (Getting Started, Active Record, Migrations, Routing, Testing) and the RSpec docs.
- AI tool (Claude Code) helped write and review parts of the code during the build. I went through each part afterwards so I can explain it.
