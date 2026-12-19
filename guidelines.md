# SimuSafety — Team Git & Jira Guidelines

This document defines the shared workflow and branch naming conventions for all **SimuSafety** tracks (`AI`, `Navigation`, `Flight_Dynamics`, `Autopilot`, `Frontend`, `Backend`).

- **GitHub Repository:** https://github.com/bad-investment/simusafety
- **Jira Board (`SIM`):** https://bad-investment.atlassian.net/jira/software/projects/SIM/boards/3?filter=&groupBy=none

---

## 1. Branch Naming Convention

Every feature or task branch **must** be linked to a Jira issue in project `SIM` and follow this exact pattern:

```text
<JIRA-KEY>-<Full-Jira-Task-Title>
```

### Formatting Rules
1. **Start with the Jira key** in uppercase (e.g., `SIM-12`), followed by `-`.
2. **Include the full Jira task title** from the beginning (`AI`, `Front`, etc.) to the end — do not shorten or omit words.
3. **Replace spaces and colons with hyphens (`-`)**:
   - Spaces (` `) become `-`
   - A colon followed by a space (`: `) becomes `--` (matching Jira's automatic branch naming format).
4. **Keep original word casing** as written in the Jira task summary.
5. **Quote branch names in shell commands** if the title contains special characters (such as `&`).

### Examples from Project History

| Jira Issue | Jira Task Summary | Branch Name |
| --- | --- | --- |
| `SIM-1` | `Front: create login page` | `SIM-1-Front--create-login-page` |
| `SIM-10` | `Ai: processes the data set From the F&N team and build the model` | `SIM-10-Ai--processes-the-data-set-From-the-F&N-team-and-build-the-model` |
| `SIM-12` | `AI: Prepare GPS fault detection technical report and model visuals` | `SIM-12-AI--Prepare-GPS-fault-detection-technical-report-and-model-visuals` |

---

## 2. Jira Task Naming Convention

Prefix task summaries with your track name followed by a colon (`:`), then a clear description of the deliverable:

- `AI: <task description>`
- `Front: <task description>`
- `Backend: <task description>`
- `F&N: <task description>` / `Controll: <task description>`

---

## 3. Standard Workflow

1. **Create or pick your Jira task** on the `SIM` board and move it to `In Progress` while working.
2. **Create your branch from up-to-date `main`**:
   ```bash
   git checkout main
   git pull origin main
   git checkout -b "SIM-<NUMBER>-<Full-Task-Title>"
   ```
3. **Commit and push your work** to your task branch (never push unfinished work directly to `main`).
4. **Open a Pull Request** targeting `main` and move the Jira task to `In Review` (then `Done` once merged).
