# Trainer runbook: GH-700 shared lab

Everything here is done by you, the trainer. Participants only use a browser.
Every AI run uses your Copilot Pro token, so only you start runs.

## Part 1 · One-time set-up (about 30 minutes)

1. **Organisation.** Create a new GitHub Free organisation for the programme.
   Settings › Member privileges › Base permissions: **Read**. Leave "Projects" on
   for members.
2. **Copilot can write.** In the new organisation, open github.com/copilot and
   ask Copilot to create one test issue in any repository there. If you get
   `403 Resource not accessible by integration`, check Settings › Third-party
   access › OAuth app policy and Settings › GitHub Apps (the Copilot app's
   repository access) before you go on.
3. **Fill in** `lab.conf` (your username) and `pairs.csv` (one row per pair;
   pair 00 is you and a test account). Participants' usernames come from the
   organiser.
4. **Token.** Create a fine-grained token: resource owner = your personal account,
   account permission **Copilot Requests: Read**, expiry the day after the
   last session. Make sure billing is set up on your Copilot plan; without it,
   every run fails.
5. **Run the script** from a fresh unzip:

   ```
   gh auth login
   gh auth refresh -h github.com -s workflow,admin:org
   ./create-lab.sh YOUR-ORG --invite
   ```

   It compiles the workflows, commits under your own Git name, creates
   `gh700-lab`, the team, the invitations, the `copilot` environment and its
   secret, runs `setup-lab`, then `scripts/admin-setup.sh` (ruleset, and a deploy key
   so the setup-lab and reset-lab buttons can still write to main). Paste the token
   when it asks; it isn't shown.
6. **Check the protection** (Settings › Rules › Rulesets › gh700-lab): bypass list
   = Organization admin and Deploy keys. Settings › Environments: `copilot` holds
   COPILOT_GITHUB_TOKEN and `lab-admin` holds LAB_DEPLOY_KEY, both main only.
   To redo any of it: `scripts/admin-setup.sh ORG/gh700-lab` (safe to run again).
7. **Rehearse** as pair 00 (Part 5), then run `reset-lab` for pair 00 only if you
   want a clean start. Keep the golden runs (Part 5) first.

## Part 2 · Before every session

| When | What |
| --- | --- |
| The evening before | Actions › **preflight** › Run workflow (AI run ticked). All rows PASS. |
| 30 minutes before | **preflight** again. Check your remaining AI credits. |
| If a row fails | Fix it, or plan to show that lab's golden run instead. |

New participants since last time: add them to `pairs.csv`, then
**setup-lab** with just their pairs (for example `07`), then **preflight**.

## Part 3 · During the labs

| Lab | You start | When |
| --- | --- | --- |
| LAB-1 | Nothing. Copilot Chat runs in each participant's own browser. | — |
| LAB-2 | The reference agent for pair 00 from the Agents tab, on screen. | Brief |
| LAB-3 | **run-all-pairs** › daily-triage › all | Minute 30, and once more at minute 45 |
| LAB-4 | **run-all-pairs** › incident-summary › all | When pairs have labelled their incidents, and once more |
| LAB-5 | **run-all-pairs** › release-notes › all | When pairs have merged their release rules |
| LAB-6 | **run-all-pairs** › compliance-check › all | When pairs have opened their procedure pull request |

`run-all-pairs` starts 6 pairs at a time (`WAVE_SIZE` in `lab.conf`) and waits for
each wave. A pair that is late: run it again with just its number.

A run fails live: open it, say what the log shows (that is Domain 4 material
too), and show the golden run for pair 00.

## Part 4 · Reset

Actions › **reset-lab**: choose the pairs (`all`, or for example `03`) and the lab.
It archives that lab's issues, closes its open pull requests, restores the pair's
files from `templates/pair/` and seeds the data again.

Fallback without the button, from a clone, as an organisation owner:
`scripts/lab.sh reset 03 lab-3`.

## Part 5 · Golden runs (rehearsal)

Run every lab once as pair 00 and keep the result:

- Don't delete the Actions history of those runs.
- Add the label `golden` to the issues and pull requests they made.
- Save screenshots in `golden/` and note the run links in `golden/README.md`.

## Part 6 · After the programme

1. Revoke the token (github.com › Settings › Developer settings).
2. Actions › disable each agentic workflow, or archive the repository.
3. Remove the team's access, or delete the organisation.

## Layer B: if Business seats arrive

- **Normal accounts:** nothing changes here. Pairs use the cloud agent from
  their own seat for LAB-2.
- **EMU:** create the repository in an organisation of the managed enterprise
  with the same script. Then, in every `.github/workflows/*.md`: add
  `copilot-requests: write` under `permissions:`, change `roles: [admin]` to
  `roles: [admin, maintainer, write]`, put back the label or pull-request
  trigger for LAB-4 and LAB-6, and run `gh aw compile`. The enterprise
  organisation pays, so pairs may start runs themselves.

## Why the token is in an environment

Anyone with Write access can push a branch with their own workflow, and a
workflow can read repository secrets. The token is therefore a secret of the
environment `copilot`, which only `main` may use, and changing `main` needs
your approval as code owner of `.github/`. The token can only make Copilot
requests, has an expiry date, and is revoked after the programme.
