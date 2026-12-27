# Task Board

Update this file whenever a task is claimed, completed, blocked, or handed off.

| ID | Task | Owner | Status | Files | Notes |
|---|---|---|---|---|---|
| A-001 | Establish project collaboration rules and starter structure | ChatGPT | Complete | `PROJECT_RULES.md`, `TASK_BOARD.md`, `README.md`, `.gitignore`, folder READMEs | Committed on `chatgpt-foundation`; not merged to main |
| A-002 | Create procedural rainy-window scene bootstrap | ChatGPT | Draft complete; runtime test pending | `animation/scene_bootstrap.py` | Five-second 854×480 environment blockout; Blender has not been run in this session |
| V-001 | Propose visual style/material/lighting module interface | Claude | Unclaimed | `visuals/**` | Claude should work on a separate `claude-visuals` branch and avoid ChatGPT-owned paths |
| I-001 | Review and integrate visual module with scene bootstrap | ChatGPT | Blocked | `integration/**` | Starts after V-001 is submitted |

## Handoff protocol
1. Claim an unassigned task here before editing.
2. Work only in the listed paths and on your own branch.
3. Commit the work and add a short handoff note with files changed, public functions, dependencies, and test status.
4. The integration owner reviews before merging.
5. If a task's scope changes, update this board before continuing.
