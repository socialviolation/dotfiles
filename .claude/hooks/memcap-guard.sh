#!/usr/bin/env bash
set -uo pipefail

payload=$(cat)
cmd=$(printf '%s' "$payload" | jq -r '.tool_input.command // empty' 2>/dev/null)
[ -n "$cmd" ] || exit 0

command -v systemd-run >/dev/null || exit 0
case "$cmd" in *systemd-run*) exit 0 ;; esac

RISKY='(^|[;&|( ])(pytest|uv run|mise run (test|broker|fixture|explain|compare)|python[0-9.]* -m pytest)|scripts/(repro|compare_paths)\.py'
printf '%s' "$cmd" | grep -qE "$RISKY" || exit 0

read -r -d '' reason <<'EOF' || true
Uncapped test run refused. Wrap it so a runaway allocation dies instead of the machine:

  systemd-run --user --scope -q -p MemoryMax=4G -p MemorySwapMax=0 -- <your command>

Exit 137 means the cap killed it. That is the answer, not something to work around by
raising the cap. Swap on this machine is zram, so it is compressed RAM, not disk: a
runaway eats the memory it is trying to spill into and the desktop dies with it. That
happened on 2026-08-19 at 18.1 GB, from reverting a fix and re-running its own test.
EOF

jq -n --arg r "$reason" '{
  hookSpecificOutput: {
    hookEventName: "PreToolUse",
    permissionDecision: "deny",
    permissionDecisionReason: $r
  }
}'
