# Train Awake — Agent Briefs

Use these briefs to run **multiple agents** (or workstreams) that implement the app. Each file is a self-contained spec for one agent.

## Order

| # | Brief | Run when |
|---|--------|----------|
| 1 | [01-data-gtfs.md](01-data-gtfs.md) | First (no deps). Can run in parallel with Agent 2. |
| 2 | [02-ios-shell.md](02-ios-shell.md) | First (no deps). Can run in parallel with Agent 1. |
| 3 | [03-location-logic.md](03-location-logic.md) | After Agent 1 and 2. |
| 4 | [04-alerts-background.md](04-alerts-background.md) | After Agent 3. |
| 5 | [05-polish.md](05-polish.md) | After Agent 4. |

## How to run an agent

In Cursor (or another AI assistant), you can say:

- *“Execute the plan in `agents/01-data-gtfs.md`”*
- *“Implement everything in `agents/02-ios-shell.md`”*
- *“Follow the tasks in `agents/03-location-logic.md`”*

The master coordination doc is [EXECUTION.md](../EXECUTION.md) in the repo root.
