# GIT CHECKPOINT POLICY

1. Commit and push after every logically completed development milestone.

2. Never accumulate large amounts of uncommitted work.

3. Before major refactoring or risky changes, create and push a checkpoint commit.

4. Maintain a `STATUS.md` file in the repository.

5. After every milestone, update `STATUS.md` with:
   - Completed work.
   - Current implementation state.
   - Remaining tasks.
   - Known bugs.
   - Tests performed.
   - Latest commit hash.
   - Exact next development steps.

6. If a task must stop for any reason:
   - Save all safe and completed work.
   - Commit and push it.
   - Update `STATUS.md`.
   - Leave clear instructions for resuming.

7. Never sacrifice data integrity to rush toward task completion.
