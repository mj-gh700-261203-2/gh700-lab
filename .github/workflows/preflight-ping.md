---
# Pre-flight: the smallest possible agentic run. If this posts its comment,
# the token, billing, policy, model and firewall all work.
on:
  workflow_dispatch:
    inputs:
      issue:
        description: "Number of the Pre-flight issue"
        required: true
        type: string
  roles: [admin]
  bots: [github-actions]
permissions:
  contents: read
  issues: read
  pull-requests: read
concurrency:
  group: "preflight-ping-${{ github.run_id }}"
  cancel-in-progress: false
  job-discriminator: ${{ github.run_id }}
engine:
  id: copilot
# The token is a secret of the environment "copilot", which only main may use,
# so a workflow pushed on a participant's branch can't read it.
environment: copilot
timeout-minutes: 10
tools:
  github:
    toolsets: [default]
safe-outputs:
  add-comment:
    target: "*"
    max: 1
---

# Pre-flight ping

Read issue #${{ github.event.inputs.issue }} and the file lab.conf. Post one comment on
issue #${{ github.event.inputs.issue }} that says "Pre-flight OK" followed by the number of
lines in pairs.csv that start with a two-digit pair number. Do nothing else.
