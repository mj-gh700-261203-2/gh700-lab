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
  group: "daily-triage-${{ inputs.pair }}"
  cancel-in-progress: false
  job-discriminator: ${{ inputs.pair }}   # each pair gets its own agent, output and conclusion slots
engine:
  id: copilot
  concurrency:
    group: "gh-aw-copilot-daily-triage-${{ inputs.pair }}"
# The token is a secret of the environment "copilot", which only main may use,
# so a workflow pushed on a participant's branch can't read it.
environment: copilot
timeout-minutes: 15
tools:
  github:
    toolsets: [default]
safe-outputs:
  add-labels:
    allowed: [access, data, reporting, how-to, p1, p2, p3,
              triaged, urgent, needs-triage]
    target: "*"
    max: 40
  add-comment:
    target: "*"
    max: 15
  create-issue:
    title-prefix: "[escalation] "
    labels: [escalation]
    max: 1
---

# Daily request triage

This run is for pair ${{ github.event.inputs.pair }} only.

Work only on open issues in this repository that have **both** the labels
"request" and "pair-${{ github.event.inputs.pair }}", and not the label "triaged".
Ignore every other issue.

Read the pair's rules in `pairs/pair-${{ github.event.inputs.pair }}/rules/triage-rules.md`
and its people in `pairs/pair-${{ github.event.inputs.pair }}/owners.md`. Follow the
rules exactly. If the rules file is missing, stop and say so.

## Output
- For each request: its labels, one comment with the suggested owner and a
  one-line reason, then "triaged".
- Never assign anyone.
- If anything is urgent, create one escalation issue titled
  "pair-${{ github.event.inputs.pair }}: urgent requests" for the on-call owner named in
  owners.md, listing each urgent request with its link and why it is urgent.
