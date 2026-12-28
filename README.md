# Bible template

A "bible" is one file per project that says everything an agent (or the owner) needs to know before touching it:
what the project is, what is live and what is only planned, the rules, the owner's decisions, what is still open,
and what changed when. This repo holds the template, two small scripts, and good examples, so every new project
gets the same kind of bible.

## Why

Agents start every job with no memory. Without one place to read, each agent re-discovers the project from
scattered docs, old notes and guesses, and two agents can act on two different stories. A bible fixes that:

- **One place to read first.** An agent reads one file and knows the current state, the rules and where to look next.
- **The owner's words are kept.** A decision is written with its date and the owner's own words, so nobody argues
  later about what was agreed.
- **It stays true.** Every change updates the bible in the same commit, and a check script catches the ones that
  did not.

## When a project gets one

Give a project a bible when any of these is true:

- more than one agent works on it, or work on it spans more than one session;
- it runs something live (a website, a bot, a server) that people depend on;
- the owner has made decisions or rules about it that an agent could break by not knowing them;
- its facts are spread across more than two or three docs.

A one-off script or a throwaway experiment does not need one.

## The rules

1. **Single source of truth.** The bible is the entry point. When two docs disagree, the newest owner-approved
   source wins, and the bible records which one won (in "Open items", under contradictions resolved).
   How-to detail can live in other docs; the bible summarizes it in a line and links there.
2. **Read it first.** Every agent reads the bible before any work on the project. The project's AGENTS.md or
   CLAUDE.md, and every agent brief, say so (see `template/agent-snippet.md`).
3. **Same-commit updates.** Any change to the project (code, config, hosts, rules, decisions, status) updates the
   bible in the same commit: the section that changed, plus one changelog row. A change that needs no section edit
   still gets a short changelog row naming its commit. If an agent cannot update it, it tells the main session the
   exact row to add.
4. **Owner decisions are dated and quoted.** Each decision row has the date (US Pacific), what was decided, and the
   owner's words in quotes when there are any ("keep everything", "no test apps"). A reversed decision is not
   deleted: its row says what replaced it.
5. **Public names vs internal names.** If anything leaves the project for the public (posts, release notes, store
   pages), the bible has a table: internal nickname on the left, what to write in public on the right.
6. **Open items.** Everything unfinished, waiting on the owner, or known broken is listed in one place, with who or
   what it waits on.
7. **Changelog.** A table at the end: date, what changed (with commit or PR numbers and the section touched),
   and who did it. Newest first.
8. **Never secrets, IPs or tokens.** No passwords, keys, tokens, webhook links, IP addresses, member or customer
   data, or people's personal details. Write the *name* of a secret and *where it lives* ("the deploy token, key
   `vault_app_deploy_token` in the project vault"), never its value. If you find a value in a bible, remove it and
   tell the main session (a value that reached git has leaked; it must be changed, not just deleted).
9. **Say how sure you are.** Each fact names where it came from (a file, a commit, a command). Anything not
   checked against a primary source is marked **[unverified]**.
10. **Live vs planned.** The status table at the top says plainly what is running today and what is only planned
    or half built. An agent must never mistake a plan for something live.

## Get it

```sh
git clone https://github.com/zle3/bible-template.git ~/projects/bible-template
```

The check script needs bash 4 or newer. macOS ships bash 3.2: run `brew install bash` first.

## Start one in 3 steps

1. **Create it:** `~/projects/bible-template/scripts/new-bible.sh ~/projects/<project>`
   This copies the template to the project's `docs/` (or `design/` if the project has that folder) as
   `<project>-bible.md`, fills the name and date, and adds the "read the bible first" lines to the project's
   AGENTS.md or CLAUDE.md (if one exists; it never overwrites, and running it twice adds nothing).
2. **Fill it:** have an agent fill each section from the project's docs, code and git history, citing a source for
   each fact, then commit it. Set the "Watched paths" line in the last section to the folders whose changes must be
   recorded.
3. **Keep it checked:** run `~/projects/bible-template/scripts/bible-check.sh <path to the bible>` before reporting
   any work, and add it to a nightly job if the project has one. It fails, in plain words, when a section is
   missing, a secret-looking value or IP address is in the file, or recent commits are not recorded.

## What is in this repo

| Path | What |
|---|---|
| `template/bible.md` | The skeleton: every section, with short instructions in each |
| `template/agent-snippet.md` | Lines for a project's AGENTS.md/CLAUDE.md, and lines for agent briefs |
| `scripts/new-bible.sh` | Creates a bible in a project (step 1 above) |
| `scripts/bible-check.sh` | Freshness and safety check for any bible |
| `examples/` | Short annotated excerpts of sections that worked well in a mature bible, made generic |

## What the check looks at

`bible-check.sh <bible> [repo]` (exit 0 = fine, 1 = something to fix, 2 = could not run):

- **Required sections:** read-first, status, rules, decisions, open items, keeping-current, changelog.
- **No secrets:** IPv4 addresses, private keys, common token shapes, webhook links.
- **Changelog date:** the newest changelog date is not older than the newest commit to the watched paths.
- **Every change recorded:** each commit to the watched paths since the "Check from" date either changed the bible
  in the same commit or is named in it by short commit id (`a1b2c3d`, or a range `a1b2c3d..e4f5a6b`).
  Older changelog rows may move to `<name>-history.md` next to the bible: a commit named there counts too. The other
  checks, the one for secrets included, do not read that file.

Settings (optional): `BIBLE_REF` (default `HEAD`; use `origin/main` to check what is pushed), `BIBLE_TZ`
(default `America/Los_Angeles`).
