# INTERRUPTION AND RECOVERY POLICY

1. Work must be organized into small, independently recoverable development milestones.

2. Commit and push after every completed logical component, rather than waiting for the entire feature or development phase to finish.

3. Never start a large new implementation if the previous milestone contains uncommitted changes.

4. Maintain a continuously updated `STATUS.md`.

5. Before beginning a lengthy implementation:
   - Identify expected milestones.
   - Define intermediate checkpoints.
   - Estimate which components can be completed and committed independently.

6. If interrupted:
   - Do not discard unfinished work.
   - Preserve all modified files.
   - Commit and push completed, tested components.
   - Update `STATUS.md`.
   - Clearly identify unfinished and untested work.

7. Never claim that unfinished functionality is complete or tested.
