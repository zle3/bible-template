# Example: decisions log

```markdown
## 9. Decisions log

### First-design decisions (2026-12-12)
| # | Decision | Date | Status now |
|---|---|---|---|
| D1 | Admin user on the servers with a hardware-key touch per run | 2026-12-12 | **Dropped** by the v3 plan (rules review S12) |
| D2 | Config code owns the platform; app deploys stay with the old queue | 2026-12-12 | **Superseded** by v3 decision 2 (config code deploys the apps) |
| D4 | Take over automatically after 60 s of silence | 2026-12-12 | **Reversed** by v3: no automatic switch without a confirmed stop of the old host |
| D7 | Music bot in the failover group | 2026-12-12 | **Kept** |

### v3 decisions (2026-12-14, plan.md §5)
| # | Decision | Status |
|---|---|---|
| 1 | Failover automatic (one watcher, confirmed stop) | Approved; watcher built 2026-12-14 (observe mode) |
| 3 | App logs to the log server with member data masked | Approved; mask test in git 9dace82; live once apps run |
| — | Review of all early rules | Approved 2026-12-14 ("approve all"); now-rows applied, cutover rows pending |

Other standing owner decisions: standing OK for non-breaking deploys (2026-10-28), one approval per change
(2026-11-12), deleted-message logging "non negotiable" (2026-11-16), backups never rewritten by a forget request
(2026-11-23).
```

A single quoted decision, written where it applies:

```markdown
### Owner-directed direct administration (owner approved 2026-12-16)
The owner said: "You need to be able to fully administer the server based off of what I tell you".
Since then agents may act directly on the hosts **when the owner asked for that change in the conversation**.
Still blocked: anything the owner did not ask for, printing any secret value, sending member data off the host.
```

## Why it works

- **Nothing is deleted.** D1, D2 and D4 were overturned, but their rows stay with **Dropped / Superseded /
  Reversed** and what replaced them. An agent reading an old doc that says "take over after 60 s" finds out here
  that it no longer holds.
- **Dates on everything**, in Pacific time, so "newest owner-approved source wins" can be applied.
- **The owner's own words in quotes** ("approve all", "non negotiable") settle later arguments about scope.
- **Each decision points to where it is written or built** (plan section, commit), so it can be checked.
