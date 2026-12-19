---
name: jira-branch-pr
description: >-
  Automates the SimuSafety Jira -> Git branch -> GitHub Pull Request workflow
  using guidelines.md conventions. Use when the user asks to create a Jira task,
  open a matching branch (SIM-XX-...), push changes, or create a linked GitHub PR.
---

# SimuSafety Jira -> Branch -> PR Workflow

Automate creating Jira tasks on the `SIM` board, creating local branches named `<JIRA-KEY>-<Full-Task-Title>` (see [guidelines.md](../../../guidelines.md)), pushing to GitHub, and opening a linked Pull Request via `gh`.

All commands use [flow.py](./scripts/flow.py) (Python 3 stdlib only, no extra packages).

---

## 1. Prerequisites & Credentials (Never Commit Secrets)

- **GitHub:** Verify `gh auth status` is active.
- **Jira:** `flow.py` looks up `JIRA_EMAIL` and `JIRA_API_TOKEN` (or `JIRA_TOKEN_FILE`) from environment variables or `~/.config/simusafety/jira.json`.
  - If missing in T3 Code, request the Atlassian API token with `request_secret` (file delivery) and save the non-secret config path once:
    ```bash
    python3 .agents/skills/jira-branch-pr/scripts/flow.py save-config \
      --email "<user-email>" \
      --token-file "<path-to-token-file>"
    ```

---

## 2. Workflows

### Workflow A: Start a New Task (`Jira Task -> Local Branch`)

1. Ensure the summary follows `<Track>: <Description>` (e.g., `AI: ...`, `Front: ...`).
2. Create the Jira task and check out its matching branch:
   ```bash
   python3 .agents/skills/jira-branch-pr/scripts/flow.py create-task \
     --summary "AI: <Task title>" \
     --description "<Short summary>" \
     --bullet "<Deliverable 1>" \
     --status "In Progress"
   ```
   Copy `key` from the JSON output and create the branch from `main` (or pass `--from-current` if local uncommitted work already exists):
   ```bash
   python3 .agents/skills/jira-branch-pr/scripts/flow.py checkout-issue --key SIM-XX
   ```

### Workflow B: Existing Jira Task (`SIM-XX -> Local Branch`)

```bash
python3 .agents/skills/jira-branch-pr/scripts/flow.py checkout-issue \
  --key SIM-XX \
  --status "In Progress"
```

### Workflow C: Ship Finished Work (`Commit -> Push -> GitHub PR -> Jira Status`)

1. Check `git status` and commit staged/intended files with clear, focused commits.
2. Push the branch, create the PR against `main`, and transition the Jira issue (e.g. `In Review` or `Done`):
   ```bash
   python3 .agents/skills/jira-branch-pr/scripts/flow.py publish-pr \
     --base main \
     --status "In Review" \
     --body "<Concise PR summary>"
   ```
3. In T3 Code, call `link_pull_request` with the returned `pr_url`.

---

## 3. Verification Checklist

- Confirm branch name format before pushing:
  ```bash
  python3 .agents/skills/jira-branch-pr/scripts/flow.py branch-name \
    --key SIM-12 \
    --summary "AI: Prepare GPS fault detection technical report and model visuals"
  ```
- Confirm `git status` is clean after committing and `gh pr view` shows the PR targeting `main` with the Jira link in the body.
