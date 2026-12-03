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
      pr:
        description: "Number of the pull request that changes the pair's procedure"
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
  group: "compliance-check-${{ inputs.pair }}"
  cancel-in-progress: false
  job-discriminator: ${{ inputs.pair }}   # each pair gets its own agent, output and conclusion slots
engine:
  id: copilot
  concurrency:
    group: "gh-aw-copilot-compliance-check-${{ inputs.pair }}"
# The token is a secret of the environment "copilot", which only main may use,
# so a workflow pushed on a participant's branch can't read it.
environment: copilot
timeout-minutes: 15
tools:
  github:
    toolsets: [default]
safe-outputs:
  create-issue:
    title-prefix: "[gap] "
    labels: [compliance-gap]
    max: 10
  add-comment:
    target: "*"
    max: 1
---

# Compliance check

This run is for pair ${{ github.event.inputs.pair }} only.

Review `pairs/pair-${{ github.event.inputs.pair }}/procedure/access-review.md` as it stands
on the head branch of pull request #${{ github.event.inputs.pr }}, using the
compliance-checklist skill and the pair's rules in
`pairs/pair-${{ github.event.inputs.pair }}/rules/compliance-rules.md`.

- Before creating a gap issue, check the open compliance-gap issues whose title
  contains "pair-${{ github.event.inputs.pair }}"; don't raise the same gap twice.
- Create one issue per gap, titled "pair-${{ github.event.inputs.pair }}: <checklist item>":
  the checklist item, what is missing and the suggested fix. The document
  owner decides.
- On pull request #${{ github.event.inputs.pr }}, post one comment listing the items that
  passed, each with its quoted evidence, and the titles of the gap issues.
