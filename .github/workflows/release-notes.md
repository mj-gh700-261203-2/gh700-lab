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
      version:
        description: "Release version, for example 1.1.0"
        required: true
        default: "1.1.0"
        type: string
  roles: [admin]            # only the trainer starts runs (they use the trainer's token)
  bots: [github-actions]    # lets the run-all-pairs workflow dispatch runs
permissions:
  contents: read
  issues: read
  pull-requests: read
  # Layer B on EMU: add "copilot-requests: write" to bill the enterprise organisation.
concurrency:
  group: "release-notes-${{ inputs.pair }}"
  cancel-in-progress: false
  job-discriminator: ${{ inputs.pair }}   # each pair gets its own agent, output and conclusion slots
engine:
  id: copilot
  concurrency:
    group: "gh-aw-copilot-release-notes-${{ inputs.pair }}"
# The token is a secret of the environment "copilot", which only main may use,
# so a workflow pushed on a participant's branch can't read it.
environment: copilot
timeout-minutes: 15
tools:
  edit:
  github:
    toolsets: [default]
safe-outputs:
  create-pull-request:
    title-prefix: "[release] "
    labels: [release]
    draft: false
    allowed-files:
      - pairs/*/release-notes/**
      - pairs/*/change-records/**
---

# Release notes and change record

This run is for pair ${{ github.event.inputs.pair }} only.

Prepare release ${{ github.event.inputs.version }} for pair ${{ github.event.inputs.pair }}.
Follow the pair's rules in `pairs/pair-${{ github.event.inputs.pair }}/rules/release-rules.md`.

1. Read `pairs/pair-${{ github.event.inputs.pair }}/last-release.md`. It gives the time of the
   last release.
2. Find every pull request merged into main after that time that has the label
   "pair-${{ github.event.inputs.pair }}". Ignore all other pull requests.
3. Write `pairs/pair-${{ github.event.inputs.pair }}/release-notes/v${{ github.event.inputs.version }}.md`.
4. Write `pairs/pair-${{ github.event.inputs.pair }}/change-records/CR-${{ github.event.inputs.version }}.md`
   from templates/change-record.md.
5. Check your work with the critic checks in the rules file, at most two revisions.

Change no other file. Open one pull request with both files, titled
"pair-${{ github.event.inputs.pair }} v${{ github.event.inputs.version }}". The pair's code owners
review it as Change & Release.
