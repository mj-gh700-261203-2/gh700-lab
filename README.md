# GH-700 shared lab

Everyone in the programme works in this one repository, in pairs. You only
need a browser: no terminal, no tokens, no installing anything.

## Your pair

- Your folder: `pairs/pair-NN/` (NN is your pair number). You and your partner
  are its code owners.
- Your label: `pair-NN`. Put it on every issue you create.
- Your board: an organisation project called "Pair NN steering" (LAB-1).

## The six labs

| Lab | Session | Scenario | You change | Someone decides |
| --- | --- | --- | --- | --- |
| LAB-1 | 2 | Meeting notes to actions | Issues drafted by Copilot, your board | Meeting chair (partner) |
| LAB-2 | 3 | Weekly status reporting | `status-reporter.agent.md`, a report in `status/` | PM (partner) |
| LAB-3 | 4 | Daily request triage | `rules/triage-rules.md` | Partner approves the rules |
| LAB-4 | 5 | Incident and anomaly summaries | `rules/incident-template.md` | Engineer (partner) |
| LAB-5 | 6 | Release notes and change records | `rules/release-rules.md` | Change & Release (partner) |
| LAB-6 | 7 | Document and compliance checks | `rules/compliance-rules.md`, `procedure/` | Document owner (partner) |

## How the AI part works

The agentic workflows in `.github/workflows/` are ready and compiled. You
don't change them. Each one reads your pair's rules from `pairs/pair-NN/rules/`
every time it runs, so a rule you change is used on the next run.

The trainer starts the runs. When a run finishes, you review what it made:
labels, comments, issues or a pull request.

## Changing a file

1. Open the file and click the pencil (Edit).
2. Make your change, then Commit changes › **Create a new branch** › Propose changes.
3. Create pull request. Your partner is asked to review it automatically.
4. Your partner approves; then you merge.

`main` is protected: every change goes through a pull request, and the code
owners of the folder must approve it.

All data here is invented. Never add real customer or personal data.
