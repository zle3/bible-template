# The {{NAME}} bible

**What this is:** the single source of truth for {{NAME}}: what it is, what is live and what is planned, how it is
built and run, the rules, the owner's decisions, and what is open. It is written for an agent with no context.
Read it before any work on {{NAME}}.
**Owner of this file:** the main session. Any change to {{NAME}} updates this file in the same commit (last section).
**Started:** {{DATE}} (Pacific). **Last full review:** {{DATE}}.
**Secrets in this file:** names and locations only, never values. No IP addresses, tokens, or personal data. If you
find one, remove it and tell the main session.

How facts are sourced: each fact names its source (`path:line`, `git <sha>`, a doc, or a command and its date).
Define any short prefixes here (for example `repo:` = this repo's root). **[unverified]** marks anything not
confirmed from a primary source.

---

## 0. Read this first

### {{NAME}} in five lines
<!-- Five numbered lines, plain words: what it is, who uses it, where the code lives, how it ships, and the one
property that must never break. -->
1. 
2. 
3. 
4. 
5. 

### Status: what is live vs planned
<!-- One row per part or phase. "State now" says live / built but off / in progress / planned / retired, with a date.
Never let a plan read like something running. Update the date in the heading when you change a row. -->
**As of {{DATE}}:**

| What | State now | Source |
|---|---|---|
|  |  |  |

### The rules you must never break
<!-- At most ten, numbered, each one sentence plus where it comes from. The full rule set is in section 6. -->
1. **Secrets by name only.** Never open, print, copy or commit a secret value; write its name and where it lives.
2. 

### If you are about to change something live, read sections 3 and 6 first.

---

## 1. Components
<!-- What the pieces are. One row each: owner-facing name (what the owner calls it), repo and path, language,
where it runs, public name if any. -->

| Component | Owner-facing name | Repo, path | Runs on | Public name |
|---|---|---|---|---|
|  |  |  |  |  |

## 2. Where it runs and where data lives
<!-- Hosts or services by name (never addresses), what each runs, how it is backed up, and how a restore is tested.
Data stores: what, where, how it is copied, how long it is kept. -->

## 3. Build, test, deploy
<!-- The exact flow from change to live, as numbered steps: branch, checks, review, merge, deploy, verify, roll back.
Name the scripts. Say who may do each step (agent, main session, owner only). -->

### Secrets
<!-- Each secret by name, what uses it, and where it lives (vault key, password manager entry, file on the owner's
PC). Never a value. Say how the owner adds or changes one (one command). -->

## 4. Operating it
<!-- Day-to-day routes: how agents read status, logs, and errors; how they make allowed changes; what they must not
touch. Include measured timings when they matter. -->

## 5. Public names vs internal names
<!-- Only if anything about this project is published (posts, release notes, store pages). Delete this section if
nothing is public. -->

| Internal name | In public write | Notes |
|---|---|---|
|  |  |  |

## 6. Rules
<!-- The full rule set, grouped (security, live systems, approvals, process). Each rule says where it is written down
(a CLAUDE.md, memory file, settings, a hook) so an agent can check it. -->

## 7. Decisions log
<!-- Every owner decision, newest last or newest first (pick one and keep it). Quote the owner's words. A reversed
decision stays, with its status saying what replaced it. -->

| # | Date (Pacific) | Decision (owner's words in quotes) | Status now |
|---|---|---|---|
| 1 | {{DATE}} | Start a bible for {{NAME}} | in force |

## 8. Agents
<!-- Which agents work on this project, what each owns, and who the main session is. How reviews and merges work. -->

## 9. Glossary
<!-- Every nickname, abbreviation and in-house term an agent might meet. -->

| Term | Meaning |
|---|---|
|  |  |

## 10. Where to find more
<!-- Links to the detailed docs this file summarizes. Do not copy their content here. -->

| Topic | Path |
|---|---|
|  |  |

## 11. Open items
<!-- Everything unfinished, waiting on the owner, or known broken. Say what each one waits on. When one is done,
mark it done with the date and commit, or move it to the changelog. -->

### Waiting on the owner

### In progress

### Known problems

### Contradictions resolved
<!-- When two sources disagree, record which won and why (the newest owner-approved source wins). -->

| Topic | Sources disagree | Resolution |
|---|---|---|

---

## 12. Keeping this current

**Any change to {{NAME}} updates this file in the same commit: the section that changed, plus one changelog row
naming the commit or PR.** A change that needs no section edit still gets a short row. If you cannot update this
file in the same commit, send the main session the exact row.

Check before reporting: `~/projects/bible-guide/scripts/bible-check.sh {{BIBLE_PATH}}`

<!-- The check reads the next two lines. Watched paths: folders or files (space-separated, relative to the repo root)
whose changes must be recorded here; "." means the whole repo. Check from: commits before this date are ignored. -->
Watched paths: .
Check from: {{DATE}}

### Changelog
<!-- Newest first. One row per change: date (Pacific), what changed with commit/PR ids and sections touched, by whom. -->

| Date (Pacific) | Change | By |
|---|---|---|
| {{DATE}} | Bible created from the bible-guide template | main session |
