# Example: "Read this first"

```markdown
## 0. Read this first

### The project in five lines
1. The "community tools" are the owner's tools for an online gaming community on Discord.
2. They are: a members server and website, a Windows desktop app, a staff console, and a Discord bot.
3. Members sign in with Discord. Everything is in daily use and treated as **production**.
4. Code lives in two private repos, `owner/app` (Rust) and `owner/bot` (Python).
5. The most important property: **message logging must never stop**, and **two copies of the bot must never run**.

### Current phase (2026-12-14, late evening Pacific)
The project is **mid-migration** from the old hand-built pair to a new pair built by configuration code.

| What | State now | Source |
|---|---|---|
| Production (every app, every member) | Still on the **old** hosts: host-a active, host-b receiving copies only | inventory.md §1-2 |
| Step 1, build the new host | **Built and verified 2026-12-14**: monitoring up, masked logs end to end, boot guard tested. **No app runs on it** (`apps_enabled: false`) | new-pair.md; git 9dace82 |
| Step 2, secrets into the vault | **Done 2026-12-15** by the owner (git b0b18f7) | git log |
| Step 3, rehearsal | **In progress**: runs without the Discord connection (owner: "no test Discord apps") | new-pair.md "Rehearsal" |
| Step 5, second new host | Not started (old standby stops first, for memory) | plan.md §4 |

### The rules you must never break
1. **Secrets by name only.** Never open, print, copy or commit a `.env`, token, key, webhook or vault value.
2. **No member data** in output, briefs, commits or posts.
3. **Never work around a denial.** A refused permission means stop, report the exact command and message, wait.
4. **One acting bot.** Never start a second copy by hand.
5. **Verify and document.** Verify every deploy within 2 minutes; docs ship in the same commit.
```

## Why it works

- **Five lines** give an agent with no context the whole picture in ten seconds, and line 5 names the one thing
  that must never break.
- **The status table separates live from planned.** "Built and verified ... No app runs on it" stops an agent from
  treating the new host as production. Each row has a date and a source.
- **Bold state words** (Done, In progress, Not started) make the table scannable.
- **Never-break rules are short and few.** The full rule set lives in a later section; these are the ones that cause
  real damage if missed.
