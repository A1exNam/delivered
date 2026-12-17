# Repository status

## Completed work

Replaced the Git checkpoint rules in [AGENTS.md](AGENTS.md) with the seven rules of the Interruption and Recovery Policy.

## Current implementation state

The repository contains the agent instructions and this status file. Application development has not started.

## Remaining tasks

No documentation tasks remain. No application tasks have been specified.

## Unfinished and untested work

No work is in progress. There is no application code to test yet.

## Known bugs

None identified in the documentation.

## Tests performed

- Verified the seven rules, three planning steps, and five recovery steps in `AGENTS.md`.
- Ran `git diff --cached --check` and confirmed the policy commit reached `origin/main`.

## Latest commit hash

`16e63dca545c8958028d012dd3b5e58a0e63a066` is the policy commit recorded by this update.
Run `git rev-parse HEAD` for the current revision including the status update.

## Exact next development steps

1. Read [AGENTS.md](AGENTS.md) and run `git status --short --branch` to check for unfinished changes.
2. Before a lengthy task, identify milestones, intermediate checkpoints, and components that can be committed independently.
3. Implement and test the first component, update this file, then commit and push the completed work.
