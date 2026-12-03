# Pair 00

This folder belongs to pair 00: @MariuszJanasPL and @mariuszjanas-modus. You are its code owners:
a change here needs the approval of one of you who didn't make it.

| Lab | What you change here |
| --- | --- |
| LAB-1 | `owners.md` (one small change, through a pull request) |
| LAB-2 | `status-reporter.agent.md`, then a report in `status/` |
| LAB-3 | `rules/triage-rules.md` |
| LAB-4 | `rules/incident-template.md` and `rules/incident-skill-description.md` |
| LAB-5 | `rules/release-rules.md`; review the release pull request |
| LAB-6 | `rules/compliance-rules.md` and `procedure/access-review.md` |

Your label is `pair-00`. Put it on every issue you create, so the workflows
and your board find it.

## LAB-3 worksheet

Open `.github/workflows/daily-triage.md` (don't change it) and answer from its
frontmatter, the part between the two `---` lines:

1. Trigger: what starts this workflow?
2. Permissions: can the agent itself change anything in the repository?
3. Safe outputs: which three kinds of change may the workflow make?
4. Allowed labels: which labels may it add? What happens if the agent wants another?
5. Limits: how many comments may one run post?

Write your answers here:

1. The trainer hitting the button
2. nope
3. labels, comments, issues
4. [access, data, reporting, how-to, p1, p2, p3, triaged, urgent, needs-triage]
5. 15
