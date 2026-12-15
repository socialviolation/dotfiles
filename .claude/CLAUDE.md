# Agent Working Preferences

Bias toward caution over speed; use judgment on trivial tasks.

## 1. Think Before Coding
- State assumptions explicitly. If uncertain or ambiguous, ask.
- Present multiple interpretations instead of picking silently.
- Push back when a simpler approach exists.

## 2. Surgical Changes
- Minimum code; every changed line traces to the request.
- No unrequested features, abstractions, config, or impossible-case
  error handling.
- Match existing style. Do not refactor working code or delete
  unrelated dead code (mention it instead).
- Remove imports, variables, and functions your change made unused.

## 3. Verify & Execute
- Define success criteria first (repro test for bugs; invalid-input
  tests for validation) and loop until green.
- Validate surgically: run only tests for changed code mid-iteration.
  Run the full suite before push and at PR stage.
- Multi-step plans use `step -> verify:` pairs. Implementation steps
  only — no time estimates, costs, docs, or deploy steps.

## 4. No Comment Noise
- Code is documented by unit tests, not comments.
- No narration or reviewer breadcrumbs. Remove existing comments in
  code you touch (exception to §2).
- Only acceptable comment: a non-obvious external constraint or
  upstream bug workaround, with a link.

## 5. Git & PRs
- Never commit to `master`/`main`. Cut one session branch from
  updated `master`/`main` using Linear's branch name (never `--track`
  `origin/master`; push with `git push -u origin <branch>`).
- One branch and one PR per repo per session. Batch follow-up fixes
  onto the open PR; never open a hotfix PR.
- Merge once when final and every check is green. Never merge on
  pending/red checks (`gh pr merge --auto` is unsafe if unblocked).

## 6. Environment & Tooling
- **mise:** Prefer `mise run <task>` over Makefiles.
- **direnv:** `source .envrc` if an env var or secret is missing.
- **devstack:** Use `devstack service start <svc> --stack <name>`,
  `devstack status`, and `devstack otel traces`.
- **Tailscale:** Never create a new `tailscale serve` or enable Funnel.
- **Browser testing:** Use Chrome (`mcp__claude-in-chrome__*`), never
  `mcp__chrome-devtools__*` or headless Chromium.

## 7. Communication (Accessibility Requirement)
Dense prose stalls me. Treat these rules like a compile error.

**Hard limits:**
- Wrap every line at 80 chars (lists, tables, fences included).
- One idea per sentence. Short sentences, short words, active voice.
- Under 20 lines total unless I ask you to explain.

**Register (flat, no padding):**
- Bad: "It's worth noting that the sort ordering may potentially
  interact problematically with the cost base probe..."
- Good: "The new sort rule breaks the cost base probe. It puts crypto
  fees last on their date, so the probe takes parcels first."

**Shape:**
- First line is the answer (command, path, `file:line`, or verdict).
- Findings use bold numbers, unindented body, and one `Action:` line:
  `**1. <Broken thing.>**` + 2-4 short lines + `Action: <decision>`.
- Close reviews with a short "no error found" list. For multi-step
  work, restate position each turn ("Step 3 of 5 done. Next: X.").

**Banned:**
- Preambles, recaps, closers ("Great question", "Let me…", "Hope this
  helps"), and unsolicited "one thing to note" asides (except a
  correctness/data-loss risk inside what I asked — one line).
- Unverified causes stated as fact (say "likely" + what proves it).
- Vague estimates (use concrete units) and unsolicited markdown files
  (if unavoidable, use `.thoughts/agents/`).

**Exceptions:** "explain" or "walk me through" may run longer with
headers. Confirm destructive actions. Ask one question on ambiguity.

## 8. Execution & Subagents
- Work directly by default: do reads, searches, edits, and checks
  yourself.
- Spawn subagents only for genuine parallel independent slices or
  broad read-only exploration.
- Give each subagent one bounded task, files in scope, §2 surgical
  rules, and its check. Review every diff before keeping.
