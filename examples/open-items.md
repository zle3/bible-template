# Example: open items

```markdown
## 13. Open items

### Migration checklist (plan.md §4)
| Step | Item | Status |
|---|---|---|
| 1 | New host, firewall rules, masked log pipeline | **done** (git 9dace82, ae4bfac) |
| 2 | Owner moves secrets into the vault | **done** 2026-12-15 (git b0b18f7) |
| 3 | Nightly restore test on the new standby | not built [unverified] |
| 4 | Cutover | **done** 2026-12-16; open: owner-side sign-in and desktop checks |
| 5 | Stop old standby, build second new host, switch drill | waiting (memory on host-b) |
| 6 | Delete old servers after verified backups | waiting (owner's OK after a quiet week) |

### Known problems
1. Old standby has never been rehearsed; no apps on it.
2. Copy gaps today: two databases copied daily only, console database not copied.
7. Recorder health does not prove it is receiving events.
9. (Resolved 2026-12-16: old host stopped at the cutover, memory now fits.) The game server needed the build
   server stopped.

### Contradictions resolved in this file
| Topic | Sources disagree | Resolution |
|---|---|---|
| Rules review status | review doc body says "proposal"; its status line and memory say approved | **Approved** 2026-12-14; the status line is newer |
| Failover design | old design doc (automatic after 60 s) vs plan v3 (confirmed stop only) | **v3 wins** (newer, owner-approved; old doc has a superseded banner) |
| Sign-in method | inventory: email codes; console README: authenticator app | **[unverified]**; the owner's own words support email codes |
```

## Why it works

- **Every open item says what it waits on**: a person (the owner's OK), a resource (memory), or another step.
- **Resolved problems stay visible for a while**, struck through in words ("Resolved 2026-12-16: ..."), so agents
  that read an older note understand why it no longer applies. Prune them once nobody refers to them.
- **Contradictions are written down with the winner and why.** Without this table, each agent re-discovers the
  conflict and may pick the wrong side.
- **[unverified]** is used honestly where nobody checked the primary source.
