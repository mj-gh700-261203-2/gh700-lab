#!/usr/bin/env bash
# create-lab.sh ORG [--invite] [--no-secret]
#
# One-time set-up of the GH-700 shared lab, run by the trainer (TRAINER.md, part 1).
# It is the only terminal step in the programme. It:
#   1. compiles the agentic workflows and makes the first commit under your Git name,
#   2. creates ORG/gh700-lab (public) and pushes it,
#   3. lets GitHub Actions create pull requests (organisation and repository),
#   4. creates the team "participants" with Write access, and with --invite
#      invites everyone in pairs.csv into it,
#   5. creates the environment "copilot", usable from main only, asks for your
#      COPILOT_GITHUB_TOKEN without showing it and saves it as that environment's
#      secret (never an organisation secret, never a plain repository secret),
#   6. runs the setup-lab workflow and waits for it,
#   7. runs scripts/admin-setup.sh: protects main with a ruleset, and gives the setup-lab
#      and reset-lab buttons a deploy key (environment lab-admin) that may bypass it.
#
# Before you run it:
#   - fill in lab.conf (TRAINER) and pairs.csv
#   - gh auth login, as an owner of ORG
#   - gh auth refresh -h github.com -s workflow,admin:org
#   - git config --global user.name / user.email   (your real name: commits use it)
set -euo pipefail
INVITE=""; SECRET=1; ARGS=()
for a in "$@"; do case "$a" in
  --invite) INVITE=1 ;; --no-secret) SECRET="" ;; *) ARGS+=("$a") ;; esac; done
set -- ${ARGS[@]+"${ARGS[@]}"}
if [ $# -lt 1 ] || [ -z "$1" ]; then
  echo "Missing the organisation name." >&2
  echo "Usage: ./create-lab.sh ORG [--invite] [--no-secret]   (ORG = the part after github.com/)" >&2; exit 1
fi
ORG="$1"; REPO="$ORG/gh700-lab"
cd "$(dirname "$0")"
# shellcheck disable=SC1091
source ./lab.conf

echo "== Checks"
gh auth status >/dev/null
if [ -d .git ] && git remote get-url origin >/dev/null 2>&1; then
  echo "This folder has already been published (it has a remote called origin)." >&2
  echo "Unzip a fresh copy into a new, empty folder and run the script from there." >&2; exit 1
fi
if [ -z "$(git config user.name)" ] || [ -z "$(git config user.email)" ]; then
  echo "Set your Git name and email first: git config --global user.name / user.email" >&2; exit 1
fi
if ! git config user.name | grep -q "[[:alpha:]]"; then
  echo "Your Git name is \"$(git config user.name)\". Set your real name first:" >&2
  echo "  git config --global --replace-all user.name \"Your Name\"" >&2; exit 1
fi
if [ -z "${TRAINER:-}" ] || [ "$TRAINER" = "YOUR-USERNAME" ]; then
  echo "Set TRAINER in lab.conf to your GitHub username first." >&2; exit 1
fi
if grep -qE 'PARTICIPANT-|YOUR-' pairs.csv; then
  echo "Warning: pairs.csv still has placeholders. You can fix it later and run setup-lab again."
fi
if gh repo view "$REPO" >/dev/null 2>&1; then echo "$REPO already exists. Delete or rename it first." >&2; exit 1; fi
gh extension list | grep -q "gh-aw" || gh extension install github/gh-aw
echo "Commits will be authored by: $(git config user.name) <$(git config user.email)>"

[ -d .git ] || git init -q -b main
echo "== Compiling the agentic workflows"
gh aw compile
chmod +x scripts/lab.sh scripts/admin-setup.sh

echo "== First commit"
git add -A
git commit -qm "GH-700 shared lab"

echo "== Creating $REPO (public: GitHub Free enforces rulesets and code owners only on public repositories)"
gh repo create "$REPO" --public --source . --remote origin --push

echo "== Letting GitHub Actions create pull requests"
gh api -X PUT "orgs/$ORG/actions/permissions/workflow" -f default_workflow_permissions=read \
  -F can_approve_pull_request_reviews=true >/dev/null || echo "   (organisation setting: set it by hand, TRAINER.md 1.4)"
gh api -X PUT "repos/$REPO/actions/permissions/workflow" -f default_workflow_permissions=read \
  -F can_approve_pull_request_reviews=true >/dev/null

echo "== Team 'participants' with Write access"
gh api "orgs/$ORG/teams" -f name=participants -f privacy=closed >/dev/null 2>&1 || true
gh api -X PUT "orgs/$ORG/teams/participants/repos/$REPO" -f permission=push >/dev/null
if [ -n "$INVITE" ]; then
  team_id=$(gh api "orgs/$ORG/teams/participants" -q .id)
  for u in $(tail -n +2 pairs.csv | grep -E '^[0-9]{2},' | cut -d, -f2,3 | tr ',' '\n' | sort -u); do
    [ "$u" = "$TRAINER" ] && continue
    if gh api "orgs/$ORG/members/$u" >/dev/null 2>&1; then
      gh api -X PUT "orgs/$ORG/teams/participants/memberships/$u" >/dev/null && echo "   $u added to the team"
    else
      id=$(gh api "users/$u" -q .id 2>/dev/null) || { echo "   !! no GitHub user $u"; continue; }
      gh api "orgs/$ORG/invitations" -F invitee_id="$id" -f role=direct_member -F "team_ids[]=$team_id" >/dev/null \
        && echo "   $u invited" || echo "   !! could not invite $u"
    fi
  done
fi

echo "== Environment 'copilot' (main only)"
gh api -X PUT "repos/$REPO/environments/copilot" --input - >/dev/null <<'JSON'
{"deployment_branch_policy":{"protected_branches":false,"custom_branch_policies":true}}
JSON
gh api -X POST "repos/$REPO/environments/copilot/deployment-branch-policies" -f name=main -f type=branch >/dev/null

if [ -n "$SECRET" ]; then
  echo "== COPILOT_GITHUB_TOKEN for the copilot environment of $REPO only"
  echo "   Fine-grained token: resource owner = your personal account, account permission Copilot Requests: Read."
  printf "   Paste the token (it won't be shown), then press Enter: "
  read -rs TOKEN; echo
  [ -n "$TOKEN" ] && printf '%s' "$TOKEN" | gh secret set COPILOT_GITHUB_TOKEN -R "$REPO" --env copilot
  unset TOKEN
fi

echo "== Running setup-lab (labels, pair folders, CODEOWNERS, seed data)"
gh workflow run setup-lab.yml -R "$REPO" -f pairs=all
sleep 15
id=$(gh run list -R "$REPO" --workflow setup-lab.yml --limit 1 --json databaseId -q '.[0].databaseId')
gh run watch "$id" -R "$REPO" --exit-status || { echo "setup-lab failed: gh run view $id -R $REPO --log-failed" >&2; exit 1; }

echo "== Protecting main (environment lab-admin, deploy key, ruleset)"
scripts/admin-setup.sh "$REPO"

echo
echo "Done: https://github.com/$REPO"
echo "Next (TRAINER.md, part 2): Actions > preflight > Run workflow."
