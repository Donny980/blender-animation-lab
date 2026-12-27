# Project Rules

## Mission
Build a low-cost, phone-friendly Blender procedural animation pipeline for short cinematic scenes and seamless ambient loops.

## Collaboration contract
- `main` is the stable branch. Never work directly on `main`.
- ChatGPT works on `chatgpt-*` branches. Claude works on `claude-*` branches.
- Merge work through pull requests after review.
- Before editing, inspect the latest task board, branch state, and recent commits.
- Never overwrite another agent's changes. If a shared file must change, coordinate first and submit a focused diff.
- Keep commits small and describe what changed, why, and how it was tested.
- Do not commit generated renders, caches, credentials, API keys, or large binary assets. Use Git LFS only after explicit agreement.
- No paid services, subscriptions, cloud compute, or credit-consuming generation without the user's explicit approval.

## Ownership
| Area | Primary owner | Allowed paths |
|---|---|---|
| Scene architecture and integration | ChatGPT | `animation/**`, `integration/**`, `tests/**` |
| Visual development | Claude | `visuals/**`, `assets/**` |
| Shared project docs | Both, coordinate first | `README.md`, `PROJECT_RULES.md`, `TASK_BOARD.md` |
| Stable release | User approval required | `main` |

Ownership is a default, not permission to edit another agent's paths. The task board takes precedence.

## Interface between systems
- Visual modules should expose documented functions and avoid executing scene changes on import.
- Animation modules should call visual modules through documented interfaces, not duplicate their implementation.
- Keep scene settings centralized where practical.
- Prefer Blender's built-in features and procedural assets before external dependencies.

## Definition of done
A task is complete when its files are committed on the assigned branch, the task board is updated, the script has been syntax-checked where possible, and any Blender runtime test limitations are clearly stated.
