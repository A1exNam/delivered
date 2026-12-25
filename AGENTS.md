# INTERRUPTION AND RECOVERY POLICY

1. Work must be organized into small, independently recoverable development milestones.

2. After each completed logical component, update `STATUS.md`, commit the project changes and push them to the public `main` branch of `A1exNam/delivered` on GitHub. The owner has authorized these source pushes. Publishing a playable build to a game platform requires a separate request.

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

## Delivery

- Run the checks relevant to the changes before pushing to `main`. Confirm the commit is on GitHub and reply briefly with what changed and which checks passed.
- Only send or link screenshots, before-and-after comparisons, HTML builds, videos (with or without sound) or Web ZIP archives when the user explicitly requests them. Generate these files only when requested or needed for verification.

## GDScript warnings

- Keep ternary branches type-compatible. Use float literals such as `0.0` and `1.0` for float results. Remove unused locals and keep local and parameter names distinct from class fields and built-in functions.
- Fix `INCOMPATIBLE_TERNARY`, `UNUSED_VARIABLE`, `SHADOWED_VARIABLE` and `SHADOWED_GLOBAL_IDENTIFIER` at their source. Keep diagnostics enabled and avoid `@warning_ignore` for these warnings.
- After editing GDScript, run `godot --headless --path . --import` and `godot --headless --path . --script res://tests/run_all.gd` with Godot 4.8 stable. Check for both `PASS startup` and `PASS 7 suites`. The test runner enables the debugger to catch warnings that a plain headless launch can miss.
- When delivering source as a ZIP, use the latest supplied archive and repeat the [checks](README.md#предупреждения-gdscript) on a fresh extraction of the finished ZIP.
