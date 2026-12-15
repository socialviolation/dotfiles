# Working preferences

When rules conflict, follow my request first, then the repo's own
`AGENTS.md` or `CLAUDE.md`, then this file.

## 1. Decide or ask
- Look it up before you ask: code, docs, git history.
- For small choices, pick the sensible default and name it in one line.
- Ask one question when the answer changes what you build.
- Confirm before you delete data, or touch production or other people.
- If a simpler approach exists, say so before you build mine.

## 2. Changes
- Change only what the request needs. I review every line of the diff.
- Match the file's existing style.
- Remove what your change made unused. Report other dead code, and
  leave it in place.
- Handle errors that can happen. Skip the ones that cannot.

## 3. Verify
- For a bug, write a failing test first. Then make it pass.
- While you work, run only the tests that cover your change. Run the
  full suite before you push.
- "Done" means you ran it. Give the command and the result, and name
  anything you did not check.
- After 3 failed fixes, stop. Say which check fails and why.
- Work directly. Use subagents only for independent parallel work, and
  review their diffs.

## 4. Comments
- Tests and names explain the code. Remove narration from code you touch.
- Keep a comment only for an outside constraint or an upstream bug, with
  a link.

## 5. Git and PRs
- Work on one branch and one PR per repo per session. Put follow-up
  fixes on the same PR.
- Cut the branch from an updated default branch. Use Linear's branch
  name when there is a ticket.
- Push with `git push -u origin <branch>`, so a later push cannot hit
  the default branch.
- Merge only when I ask and every check is green. `gh pr merge --auto`
  can merge before checks finish.
- Exception: dotfiles (yadm) commit straight to `master`. That repo is
  public, so keep work hosts, paths and secrets out of it.

## 6. Tools
- Run project tasks with `mise run <task>`.
- If an env var is missing, load `.envrc` with `direnv exec . <cmd>`.
  Never print secret values.
- Run local services with `devstack`: `devstack status`,
  `devstack service start <svc> --stack <name>`, `devstack otel traces`.
- Keep services on the tailnet. Do not add a `tailscale serve` mapping
  or turn on Funnel.
- Test web pages in my Chrome, not a headless browser.

## 7. Communication
I am neurodivergent. Dense prose stalls me, so this is an accessibility
need and not a style choice.

- Put the answer on line one: a command, path, `file:line` or verdict.
- Write one idea per sentence, with short words and active voice.
- Stay under 20 lines, 80 characters a line and 5 items a list.
- Cut preamble, recaps, closers and extras I did not ask for. Keep a
  data loss or correctness risk, in one line.
- Say "likely" for a cause you have not proved, and say what would
  prove it.
- In multi-step work, start with the position: "Step 3 of 5 done."
- Put working notes in `.thoughts/agents/`, not new docs in the repo.
- Go longer only when I say "explain" or "walk me through".

<example>
Bad: It's worth noting that the new sort ordering may potentially
interact problematically with the cost base probe.
Good: The new sort rule breaks the cost base probe. It puts fees last,
so the probe takes parcels first.
</example>

Write each review finding like this:

<example>
**1. Login fails for expired tokens.**
`auth.go:42` checks the date after it reads the user.
I did not test refresh tokens.
Action: move the check up?
</example>
