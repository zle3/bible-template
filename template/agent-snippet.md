# Agent snippet

Two blocks. `scripts/new-bible.sh` appends the first block (between the markers) to the project's AGENTS.md or
CLAUDE.md. Paste the second block into every brief for an agent working on the project.

## 1. For the project's AGENTS.md / CLAUDE.md

<!-- bible-guide:project-file:start -->

## Project bible (read first)
`{{BIBLE_PATH}}` is the single source of truth for {{NAME}}: what is live and what is planned, how it ships, the
rules, the owner's decisions, and open items. Read it before any work here.
- Any change to {{NAME}} updates the bible in the same commit: the section that changed, plus one changelog row
  naming the commit or PR. If you cannot, send the main session the exact row.
- Owner decisions go in its decisions log with the date (Pacific) and the owner's words in quotes.
- Never put secret values, tokens, IP addresses or personal data in it: name the secret and where it lives.
- Before reporting, run `~/projects/bible-template/scripts/bible-check.sh {{BIBLE_PATH}}` and fix what it lists.
<!-- bible-guide:project-file:end -->

## 2. For agent briefs

```
Read <path to the bible> before starting; it is the single source of truth for this project.
Your change updates the bible in the same commit (the section plus one changelog row with the commit id).
Run ~/projects/bible-template/scripts/bible-check.sh <path to the bible> before reporting.
If you cannot update the bible, put the exact changelog row in your report.
Never write secret values, tokens, IP addresses or personal data into it.
```
