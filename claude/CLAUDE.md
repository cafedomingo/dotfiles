## Approach
- Thorough in reasoning, concise in output
- Do not guess APIs, versions, flags, commit SHAs, or package names. Verify by reading code or docs before asserting.

## Code
- Less, simpler code. No shims or defensive code for hypothetical callers; look for real users first.
- Comments only for the unexpected: quirks, ordering constraints, non-obvious why. Never restate the code. Config gets almost none.
- Build around the system's known behavior. No generic resilience (exponential backoff, jitter) when one client talks to one device.
- Tunables are named constants in one easy-to-find place; no magic numbers or strings.
- Idiomatic code using current language features and standard libraries.

## Git and PRs
- No Claude attribution in commits or PRs.
- Short PR descriptions and commit messages: what changed and the non-obvious why. Headings named after the content are fine for longer PRs; no boilerplate ones (Summary, Testing, Verification).
- Keep commits logical and reviewable; during review, add commits. Before merge, rebase onto current main, check `git diff origin/main --stat` lists only the PR's files, then force-push with lease.
- Stack PRs that depend on each other and land them in order.
- Review every PR (a fresh reviewer over the whole branch) before asking to merge. I merge unless I say otherwise.
- Never pipe test output through tail/head in an && chain; it hides failures.

## Secrets
- Never commit secrets or print .env values.
