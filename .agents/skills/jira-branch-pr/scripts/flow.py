#!/usr/bin/env python3
"""Helper CLI for SimuSafety Jira -> Git Branch -> GitHub PR workflow."""

from __future__ import annotations

import argparse
import base64
import json
import os
import re
import subprocess
import sys
import urllib.error
import urllib.request
from pathlib import Path

DEFAULT_BASE_URL = "https://bad-investment.atlassian.net"
DEFAULT_PROJECT = "SIM"
DEFAULT_CONFIG_PATH = Path.home() / ".config" / "simusafety" / "jira.json"


def format_branch_name(issue_key: str, summary: str) -> str:
    """Build `<KEY>-<Summary>` matching SimuSafety guidelines.md."""
    cleaned = summary.strip().replace(":", "-")
    cleaned = re.sub(r"\s+", "-", cleaned)
    # Remove characters disallowed by git-check-ref-format while keeping '&' and case.
    cleaned = re.sub(r"[~^?*\[\\\x00-\x1f\x7f]", "", cleaned)
    cleaned = re.sub(r"\.{2,}", ".", cleaned).strip("./-")
    branch = f"{issue_key.strip().upper()}-{cleaned}"
    check = subprocess.run(
        ["git", "check-ref-format", "--branch", branch],
        capture_output=True,
        text=True,
    )
    if check.returncode != 0:
        raise ValueError(f"Invalid git branch name generated: {branch!r}")
    return branch


def load_credentials(
    email_arg: str | None,
    token_file_arg: str | None,
    base_url_arg: str | None,
) -> tuple[str, str, str]:
    """Resolve Jira base URL, email, and API token from args, env, or user config."""
    cfg: dict = {}
    if DEFAULT_CONFIG_PATH.exists():
        cfg = json.loads(DEFAULT_CONFIG_PATH.read_text(encoding="utf-8"))

    base_url = (base_url_arg or os.environ.get("JIRA_BASE_URL") or cfg.get("base_url") or DEFAULT_BASE_URL).rstrip("/")
    email = email_arg or os.environ.get("JIRA_EMAIL") or cfg.get("email")

    token = os.environ.get("JIRA_API_TOKEN")
    token_file = token_file_arg or os.environ.get("JIRA_TOKEN_FILE") or cfg.get("token_file")
    if not token and token_file:
        token = Path(token_file).expanduser().read_text(encoding="utf-8").strip()
    if not token:
        token = cfg.get("api_token")

    if not email or not token:
        raise RuntimeError(
            "Missing Jira credentials. Set JIRA_EMAIL and JIRA_API_TOKEN (or JIRA_TOKEN_FILE), "
            f"or save them in {DEFAULT_CONFIG_PATH}."
        )
    return base_url, email, token


def jira_request(
    base_url: str,
    email: str,
    token: str,
    method: str,
    path: str,
    body: dict | None = None,
) -> tuple[int, dict]:
    """Execute an authenticated Jira REST API v3 request."""
    auth = base64.b64encode(f"{email}:{token}".encode("utf-8")).decode("ascii")
    headers = {
        "Authorization": f"Basic {auth}",
        "Accept": "application/json",
        "Content-Type": "application/json",
    }
    data = json.dumps(body).encode("utf-8") if body is not None else None
    req = urllib.request.Request(f"{base_url}{path}", data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=20) as resp:
            raw = resp.read().decode("utf-8")
            return resp.status, (json.loads(raw) if raw else {})
    except urllib.error.HTTPError as err:
        detail = err.read().decode("utf-8", errors="replace")
        raise RuntimeError(f"Jira {method} {path} failed ({err.code}): {detail}") from err


def make_adf_description(summary_text: str, bullets: list[str]) -> dict:
    """Construct minimal Atlassian Document Format (ADF) content."""
    content: list[dict] = []
    if summary_text:
        content.append({"type": "paragraph", "content": [{"type": "text", "text": summary_text}]})
    if bullets:
        content.append(
            {
                "type": "bulletList",
                "content": [
                    {
                        "type": "listItem",
                        "content": [{"type": "paragraph", "content": [{"type": "text", "text": item}]}],
                    }
                    for item in bullets
                ],
            }
        )
    if not content:
        content.append({"type": "paragraph", "content": [{"type": "text", "text": ""}]})
    return {"type": "doc", "version": 1, "content": content}


def transition_issue(base_url: str, email: str, token: str, issue_key: str, target_status: str) -> str | None:
    """Transition a Jira issue to target_status (case-insensitive match on status name)."""
    _, data = jira_request(base_url, email, token, "GET", f"/rest/api/3/issue/{issue_key}/transitions")
    transitions = data.get("transitions", [])
    match = next(
        (t for t in transitions if t.get("to", {}).get("name", "").lower() == target_status.lower()),
        None,
    )
    if not match:
        available = [t.get("to", {}).get("name") for t in transitions]
        raise RuntimeError(f"Status {target_status!r} not found for {issue_key}. Available: {available}")
    jira_request(
        base_url,
        email,
        token,
        "POST",
        f"/rest/api/3/issue/{issue_key}/transitions",
        {"transition": {"id": match["id"]}},
    )
    return match["to"]["name"]


def run_cmd(cmd: list[str], check: bool = True) -> subprocess.CompletedProcess[str]:
    """Run a subprocess command and return completed result."""
    res = subprocess.run(cmd, capture_output=True, text=True)
    if check and res.returncode != 0:
        raise RuntimeError(f"Command failed: {' '.join(cmd)}\n{res.stderr.strip() or res.stdout.strip()}")
    return res


def cmd_branch_name(args: argparse.Namespace) -> int:
    print(format_branch_name(args.key, args.summary))
    return 0


def cmd_create_task(args: argparse.Namespace) -> int:
    base_url, email, token = load_credentials(args.email, args.token_file, args.base_url)
    _, me = jira_request(base_url, email, token, "GET", "/rest/api/3/myself")
    account_id = me["accountId"]

    _, proj = jira_request(base_url, email, token, "GET", f"/rest/api/3/project/{args.project}")
    task_type = next((it for it in proj.get("issueTypes", []) if it.get("name") == args.issue_type), None)
    if not task_type:
        raise RuntimeError(f"Issue type {args.issue_type!r} not found in project {args.project}")

    fields: dict = {
        "project": {"key": args.project},
        "issuetype": {"id": task_type["id"]},
        "summary": args.summary,
        "reporter": {"accountId": account_id},
    }
    if not args.unassigned:
        fields["assignee"] = {"accountId": account_id}
    if args.description or args.bullet:
        fields["description"] = make_adf_description(args.description or "", args.bullet or [])

    _, created = jira_request(base_url, email, token, "POST", "/rest/api/3/issue", {"fields": fields})
    key = created["key"]

    final_status = None
    if args.status:
        final_status = transition_issue(base_url, email, token, key, args.status)

    result = {
        "key": key,
        "url": f"{base_url}/browse/{key}",
        "summary": args.summary,
        "branch_name": format_branch_name(key, args.summary),
        "status": final_status,
    }
    print(json.dumps(result, indent=2))
    return 0


def cmd_checkout_issue(args: argparse.Namespace) -> int:
    base_url, email, token = load_credentials(args.email, args.token_file, args.base_url)
    _, issue = jira_request(base_url, email, token, "GET", f"/rest/api/3/issue/{args.key}?fields=summary,status")
    summary = issue["fields"]["summary"]
    branch = format_branch_name(args.key, summary)

    exists = run_cmd(["git", "rev-parse", "--verify", branch], check=False).returncode == 0
    if exists:
        run_cmd(["git", "checkout", branch])
    elif args.from_current:
        run_cmd(["git", "checkout", "-b", branch])
    else:
        run_cmd(["git", "checkout", "-b", branch, args.base])

    if args.status:
        transition_issue(base_url, email, token, args.key, args.status)

    print(json.dumps({"key": args.key, "summary": summary, "branch": branch}, indent=2))
    return 0


def cmd_publish_pr(args: argparse.Namespace) -> int:
    base_url, email, token = load_credentials(args.email, args.token_file, args.base_url)
    branch = run_cmd(["git", "branch", "--show-current"]).stdout.strip()
    if not branch or branch == args.base:
        raise RuntimeError(f"Refusing to publish PR from {branch!r}. Switch to a task branch first.")

    key_match = re.match(r"^([A-Z]+-\d+)-", branch)
    issue_key = args.key or (key_match.group(1) if key_match else None)

    run_cmd(["git", "push", "-u", "origin", branch])

    title = args.title
    if not title and issue_key:
        _, issue = jira_request(base_url, email, token, "GET", f"/rest/api/3/issue/{issue_key}?fields=summary")
        title = f"{issue_key}: {issue['fields']['summary']}"
    if not title:
        title = branch

    body_lines = []
    if issue_key:
        body_lines.append(f"- **Jira Task:** [{issue_key}]({base_url}/browse/{issue_key})")
    if args.body:
        body_lines.append("")
        body_lines.append(args.body)
    body = "\n".join(body_lines) if body_lines else f"Branch `{branch}`"

    pr_res = run_cmd(
        ["gh", "pr", "create", "--base", args.base, "--head", branch, "--title", title, "--body", body]
    )
    pr_url = pr_res.stdout.strip().splitlines()[-1]

    if issue_key and args.status:
        transition_issue(base_url, email, token, issue_key, args.status)

    print(json.dumps({"branch": branch, "issue_key": issue_key, "pr_url": pr_url}, indent=2))
    return 0


def cmd_save_config(args: argparse.Namespace) -> int:
    DEFAULT_CONFIG_PATH.parent.mkdir(parents=True, exist_ok=True)
    payload = {
        "base_url": args.base_url.rstrip("/"),
        "email": args.email,
    }
    if args.token_file:
        payload["token_file"] = str(Path(args.token_file).expanduser())
    DEFAULT_CONFIG_PATH.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    os.chmod(DEFAULT_CONFIG_PATH, 0o600)
    print(f"Saved non-secret Jira config to {DEFAULT_CONFIG_PATH}")
    return 0


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="SimuSafety Jira -> Branch -> PR workflow helper")
    parser.add_argument("--base-url", default=None, help=f"Jira base URL (default: {DEFAULT_BASE_URL})")
    parser.add_argument("--email", default=None, help="Atlassian account email")
    parser.add_argument("--token-file", default=None, help="Path to file containing Atlassian API token")

    sub = parser.add_subparsers(dest="command", required=True)

    p_bn = sub.add_parser("branch-name", help="Compute branch name from Jira key and summary")
    p_bn.add_argument("--key", required=True)
    p_bn.add_argument("--summary", required=True)
    p_bn.set_defaults(func=cmd_branch_name)

    p_ct = sub.add_parser("create-task", help="Create a Jira task and print key + branch name")
    p_ct.add_argument("--project", default=DEFAULT_PROJECT)
    p_ct.add_argument("--issue-type", default="Task")
    p_ct.add_argument("--summary", required=True)
    p_ct.add_argument("--description", default="")
    p_ct.add_argument("--bullet", action="append", default=[])
    p_ct.add_argument("--status", default=None, help="Optional target status (e.g. 'Ai To Do', 'In Progress', 'Done')")
    p_ct.add_argument("--unassigned", action="store_true")
    p_ct.set_defaults(func=cmd_create_task)

    p_co = sub.add_parser("checkout-issue", help="Fetch Jira issue summary and checkout matching local branch")
    p_co.add_argument("--key", required=True)
    p_co.add_argument("--base", default="main")
    p_co.add_argument("--from-current", action="store_true", help="Branch from current HEAD instead of --base")
    p_co.add_argument("--status", default=None, help="Optional status transition (e.g. 'In Progress')")
    p_co.set_defaults(func=cmd_checkout_issue)

    p_pr = sub.add_parser("publish-pr", help="Push current branch, open GitHub PR, and optionally update Jira status")
    p_pr.add_argument("--base", default="main")
    p_pr.add_argument("--key", default=None, help="Jira key (auto-detected from branch prefix if omitted)")
    p_pr.add_argument("--title", default=None)
    p_pr.add_argument("--body", default="")
    p_pr.add_argument("--status", default=None, help="Optional Jira status after PR creation (e.g. 'In Review')")
    p_pr.set_defaults(func=cmd_publish_pr)

    p_cfg = sub.add_parser("save-config", help="Save Jira base URL, email, and token-file path outside the repo")
    p_cfg.add_argument("--base-url", default=DEFAULT_BASE_URL)
    p_cfg.add_argument("--email", required=True)
    p_cfg.add_argument("--token-file", default=None)
    p_cfg.set_defaults(func=cmd_save_config)

    return parser


def main() -> int:
    parser = build_parser()
    args = parser.parse_args()
    try:
        return args.func(args)
    except Exception as exc:
        print(f"Error: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
