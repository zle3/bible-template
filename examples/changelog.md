# Example: changelog rows

```markdown
### How freshness is enforced (owner 2026-12-16: "Make sure the bible is always updated")
- The check lists every change commit since the floor date that the bible does not name by short id; it runs
  before every agent report and nightly in the drift report.
- A commit that needs no section change still gets its id in a changelog row (a short row is fine).

### Changelog
| Date (Pacific) | Change | By |
|---|---|---|
| 2026-12-17 | Bot PR #718 giveaway channel list (merge 99ce79f4). Pin: git 8138e8c. Applied 2:17 AM, changed=4 failed=0. Checked: registry matches, status ok, errors 15m only the usual startup warnings (§5, §7) | deployer for main session |
| 2026-12-16 | Standby alert was page cache, not pressure (read-only check). Alert rule now uses the guest's own available memory; tests pass; alert resolved (git 03d4b89). Standby itself untouched (§0, §2) | alerts agent for main session |
| 2026-12-16 | Bible freshness enforced: check script (git aee4729), nightly in the drift report; rule added to the five project agents (§14) | bible-check agent for main session |
| 2026-12-15 | Cutover done 8:43-8:53 PM: old host stopped and autostart off, final copy verified, DNS moved, 10-minute checklist passed (git b5b71dd, ddd9294, 4de1480) (§0, §13) | rehearsal agent for main session |
| 2026-12-14 | First version: from plan v3, inventory, rules review, design docs, both repos, config repo, memory, agent files | agent for main session |
```

## Why it works

- **Each row names its commits or PRs** (`git 8138e8c`, `PR #718`). That is what makes the freshness check possible:
  the script looks for the short id in the file.
- **Each row says which sections changed** (`§5, §7`), so a reader can jump to the new facts.
- **Each row says what was verified and how** ("changed=4 failed=0", "errors 15m clean"), not just "deployed".
  Things not checked are called "pending".
- **Times are Pacific, in plain words** ("2:17 AM"), and "By" says which agent did it for whom.
- **A rule with the owner's words** ("Make sure the bible is always updated") explains why the check exists.

Tip: keep rows newest first. The mature bible this comes from drifted into mixed order, which made it harder to
read; the check only needs the dates, not the order.
