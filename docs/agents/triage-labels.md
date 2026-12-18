# Triage Labels

The skills speak in terms of five canonical triage roles. This file maps those roles to the actual label strings used in this repo's issue tracker.

| Label in mattpocock/skills | Label in our tracker | Meaning                                  |
| -------------------------- | -------------------- | ---------------------------------------- |
| `needs-triage`             | `needs-triage`       | Maintainer needs to evaluate this issue  |
| `needs-info`               | `needs-info`         | Waiting on reporter for more information |
| `ready-for-agent`          | `ready-for-agent`    | Fully specified, ready for an AFK agent  |
| `ready-for-human`          | `ready-for-human`    | Requires human implementation            |
| `wontfix`                  | `wontfix`            | Will not be actioned                     |

When a skill mentions a role (e.g. "apply the AFK-ready triage label"), use the corresponding label string from this table.

Edit the right-hand column to match whatever vocabulary you actually use.

## Notes for this repo

Issues live in the `HOMEP` project of `hprb` (see `docs/agents/issue-tracker.md`). All `hprb`
projects share one set of labels. `needs-triage`, `ready-for-agent`, and `ready-for-human`
exist; `needs-info` and `wontfix` do not. `hprb` does not create a label on first use, so
create it once, then apply it:

```bash
hprb label create needs-info
hprb issue update HOMEP-123 --add-label needs-info
```

Check what already exists with `hprb label list`. Use `--add-label` / `--remove-label` to
change labels; each flag keeps the other labels on the issue.
