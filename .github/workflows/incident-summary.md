---
# GH-700 shared lab. Frontmatter is frozen: the trainer compiles it once.
# Participants change only their rules in pairs/pair-NN/rules/, which the body
# below reads at run time (no compile needed).
on:
  workflow_dispatch:
    inputs:
      pair:
        description: "Pair number, two digits, for example 03"
        required: true
        type: string

  roles: [admin]            # only the trainer starts runs (they use the trainer's token)
  bots: [github-actions]    # lets the run-all-pairs workflow dispatch runs
permissions:
  contents: read
  issues: read
  pull-requests: read
  # Layer B on EMU: add "copilot-requests: write" to bill the enterprise organisation.
concurrency:
  group: "incident-summary-${{ inputs.pair }}"
  cancel-in-progress: false
  job-discriminator: ${{ inputs.pair }}   # each pair gets its own agent, output and conclusion slots
engine:
  id: copilot
  concurrency:
    group: "gh-aw-copilot-incident-summary-${{ inputs.pair }}"
# The token is a secret of the environment "copilot", which only main may use,
# so a workflow pushed on a participant's branch can't read it.
environment: copilot
timeout-minutes: 15
tools:
  github:
    toolsets: [default]
safe-outputs:
  add-comment:
    target: "*"
    max: 5
  add-labels:
    allowed: [sev-1, sev-2, sev-3, needs-engineer-review]
    target: "*"
    max: 10
---

# Incident summaries

This run is for pair ${{ github.event.inputs.pair }} only.

Work only on open issues that have **both** the labels "incident" and
"pair-${{ github.event.inputs.pair }}", and no severity label yet (sev-1, sev-2 or sev-3).
Ignore every other issue.

For each one, use the incident-summary skill (.github/skills/incident-summary/)
with the pair's template, `pairs/pair-${{ github.event.inputs.pair }}/rules/incident-template.md`.

- Post the summary as one comment on the issue, following the template exactly.
- Add one severity label. If the report doesn't state a severity, choose it
  from the impact and say why in the summary.
- Add needs-engineer-review when the skill's rules say so.
- Never invent a cause, a number or a time.
