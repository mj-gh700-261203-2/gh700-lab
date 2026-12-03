---
name: incident-summary
description: Use when summarising an operational incident or anomaly
  report into the team's standard incident summary.
---
Summarise the report with the pair's template: pairs/pair-NN/rules/incident-template.md,
where NN is the pair the issue belongs to (its pair-NN label). If that file is
missing, use template.md in this folder.

- Impact: who and what was affected, with numbers only if the report
  gives them.
- Timeline: times exactly as stated, oldest first.
- Suspected cause: only what the report supports; otherwise "Unknown".
- Actions taken: as stated.
- Open questions: every missing or unclear fact.

Recommend needs-engineer-review when severity is 1 or 2, when any section
is missing data, or when the cause is unknown.
