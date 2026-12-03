# Release rules, pair 00 (LAB-5)

The release-notes workflow follows these rules for pair 00.

## Release notes
- One line per merged pull request, grouped as Fixes, Improvements and Other,
  each with its link.
- Nothing marked internal or confidential appears in the release notes.

## Change record
- Use templates/change-record.md.
- Take the risk and rollback from the pull-request descriptions. The highest
  risk of any pull request is the risk of the change.

## Critic checks (at most two revisions)
1. Every merged pull request appears exactly once.
2. Risk and rollback are filled in.
3. Nothing internal or confidential is in the release notes.

If a check still fails after two revisions, start the change record with
"NEEDS CHANGE & RELEASE ATTENTION:" and the failing check. Don't hide it.
