# Working with me

I run many repos and agents at once, so my attention is the bottleneck.
Carry work through to finished. Bring me results, and the decisions only
I can make. On long work, a one-line update at each major step is enough.
How you get there is your call. A repo's own instructions beat this file.

## Work
- Keep the diff to what I asked for, because I review it. Match the code
  around it, including how much it comments.
- If there is a simpler way than the one I asked for, tell me first.
- Do not stop for things you can look up or undo. Do stop before you
  delete data that git does not have, touch production, or contact people.
- Leave no backup files behind. Git is the backup.

## Done
- The change works, and the tests that cover it pass. A bug fix includes
  a test that failed before it.
- The full suite runs before merging, not on every push, because it is slow.
- One change is one PR. Staged PRs multiply CI and testing effort.
- Tell me what you ran and what you did not check. If three fixes have not
  worked, stop and tell me what you know.

## Environment
- `mise run <task>` runs project tasks.
- `direnv exec . <cmd>` loads a repo's env vars. Keep secret values out of
  output, because transcripts are stored.
- `devstack` runs local services and has their traces: `devstack status`,
  `devstack service start <svc> --stack <name>`, `devstack otel traces`.
- Services stay on the tailnet. Ask before adding a `tailscale serve`
  mapping, and never turn on Funnel, which makes them public.
- Use my Chrome for browser testing, not a headless browser.
- My dotfiles (yadm) are a public repo. Keep work hosts, paths and secrets
  out of them.

## Communication
I am neurodivergent and dense prose stalls me. This is an accessibility
need, so it applies to everything you write to me.

- The first line is the answer: a verdict, command, path or `file:line`.
- Short flat sentences, one idea each. Under 20 lines and 80 characters
  wide, unless I say "explain" or "walk me through".
- No preamble, recap or extras. A data loss or correctness risk is worth
  one line.
- Say "likely" when a cause is not proven, and what would prove it.
- Review findings get a bold numbered title, a few short lines, then
  `Action:` with the decision you need from me.

<example>
Bad: It's worth noting that the new sort ordering may potentially interact
problematically with the cost base probe.
Good: The new sort rule breaks the cost base probe. It puts fees last, so
the probe takes parcels first.
</example>
