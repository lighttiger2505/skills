#!/usr/bin/env python3
"""Enable Claude Code task tools for the current user in one project only.

Writes three personal (uncommitted) things under the project root:
  1. .claude/settings.local.json  -> env.CLAUDE_CODE_ENABLE_TODO_TOOLS = "1" (merged, other keys kept)
  2. CLAUDE.local.md              -> task-tracking instructions between markers (replaced if present)
  3. .git/info/exclude            -> ignores CLAUDE.local.md and .claude/settings.local.json

Idempotent: running it twice gives the same result.
Usage: setup.py [PROJECT_ROOT]   (default: git toplevel of cwd, else cwd)
"""
import json
import subprocess
import sys
from pathlib import Path

ENV_KEY = "CLAUDE_CODE_ENABLE_TODO_TOOLS"
START = "<!-- setup-tasklist:start -->"
END = "<!-- setup-tasklist:end -->"
SNIPPET = Path(__file__).resolve().parent.parent / "task-tracking.md"


def git(root, *args):
    r = subprocess.run(["git", "-C", str(root), *args], capture_output=True, text=True)
    return r.stdout.strip() if r.returncode == 0 else None


def project_root(arg):
    if arg:
        return Path(arg).resolve()
    top = git(Path.cwd(), "rev-parse", "--show-toplevel")
    return Path(top) if top else Path.cwd()


def update_settings(root):
    path = root / ".claude" / "settings.local.json"
    data = {}
    if path.exists() and path.read_text().strip():
        try:
            data = json.loads(path.read_text())
        except json.JSONDecodeError as e:
            sys.exit(f"ERROR: {path} is not valid JSON ({e}). Fix it by hand; nothing was changed.")
        if not isinstance(data, dict):
            sys.exit(f"ERROR: {path} is not a JSON object; nothing was changed.")
    env = data.setdefault("env", {})
    if not isinstance(env, dict):
        sys.exit(f"ERROR: 'env' in {path} is not an object; nothing was changed.")
    if env.get(ENV_KEY) == "1":
        return f"unchanged  {path.relative_to(root)}"
    env[ENV_KEY] = "1"
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n")
    return f"updated    {path.relative_to(root)}"


def update_claude_local(root):
    path = root / "CLAUDE.local.md"
    block = f"{START}\n{SNIPPET.read_text().strip()}\n{END}\n"
    text = path.read_text() if path.exists() else ""
    if START in text and END in text:
        head, rest = text.split(START, 1)
        tail = rest.split(END, 1)[1].lstrip("\n")
        new = head + block + (("\n" + tail) if tail else "")
    else:
        # Leave exactly one blank line between existing content and the block.
        new = (text.rstrip("\n") + "\n\n" if text.strip() else "") + block
    if new == text:
        return f"unchanged  {path.relative_to(root)}"
    path.write_text(new)
    return f"updated    {path.relative_to(root)}"


def update_exclude(root):
    rel = git(root, "rev-parse", "--git-path", "info/exclude")
    if rel is None:
        return "skipped    .git/info/exclude (not a git repository)"
    path = Path(rel) if Path(rel).is_absolute() else root / rel
    lines = path.read_text().splitlines() if path.exists() else []
    wanted = ["/CLAUDE.local.md", "/.claude/settings.local.json"]
    missing = [w for w in wanted if w not in lines]
    if not missing:
        return "unchanged  .git/info/exclude"
    path.parent.mkdir(parents=True, exist_ok=True)
    body = "\n".join(lines + ["# setup-tasklist (personal files)"] + missing) + "\n"
    path.write_text(body)
    return "updated    .git/info/exclude"


def main():
    root = project_root(sys.argv[1] if len(sys.argv) > 1 else None)
    print(f"project: {root}")
    for step in (update_settings, update_claude_local, update_exclude):
        print("  " + step(root))
    tracked = git(root, "ls-files", "CLAUDE.local.md", ".claude/settings.local.json")
    if tracked:
        print(f"WARNING: already tracked by git (exclude has no effect): {tracked}")


if __name__ == "__main__":
    main()
