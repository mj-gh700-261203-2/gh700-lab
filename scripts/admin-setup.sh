#!/usr/bin/env bash
# scripts/admin-setup.sh ORG/REPO
#
# Protects main and lets the setup-lab and reset-lab buttons still write to it.
# Safe to run again. create-lab.sh calls it as its last step; run it yourself to
# repair or redo the protection. Needs: gh, logged in as an owner of the organisation.
#
#   1. environment "lab-admin", usable from main only
#   2. a deploy key with write access; its private half becomes the secret
#      LAB_DEPLOY_KEY of that environment (the key never touches disk for long)
#   3. the ruleset "gh700-lab: reviewed pull requests" on main, with two bypasses:
#      organisation admins and deploy keys
#   4. a check that COPILOT_GITHUB_TOKEN sits in the copilot environment
set -euo pipefail
REPO="${1:?Usage: scripts/admin-setup.sh ORG/REPO}"
RULESET="gh700-lab: reviewed pull requests"
KEY_TITLE="gh700-lab buttons (setup-lab, reset-lab)"

echo "== Environment 'lab-admin' (main only)"
gh api -X PUT "repos/$REPO/environments/lab-admin" --input - >/dev/null <<'JSON'
{"deployment_branch_policy":{"protected_branches":false,"custom_branch_policies":true}}
JSON
gh api "repos/$REPO/environments/lab-admin/deployment-branch-policies" -q '.branch_policies[].name' | grep -qx main \
  || gh api -X POST "repos/$REPO/environments/lab-admin/deployment-branch-policies" -f name=main -f type=branch >/dev/null

echo "== Deploy key for the buttons"
for id in $(gh api "repos/$REPO/keys" -q ".[] | select(.title==\"$KEY_TITLE\") | .id"); do
  gh api -X DELETE "repos/$REPO/keys/$id" >/dev/null && echo "   replaced the old key"
done
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
ssh-keygen -q -t ed25519 -N "" -C "gh700-lab-buttons" -f "$tmp/key"
gh repo deploy-key add "$tmp/key.pub" -R "$REPO" --allow-write -t "$KEY_TITLE" >/dev/null
gh secret set LAB_DEPLOY_KEY -R "$REPO" --env lab-admin < "$tmp/key"
rm -rf "$tmp"
echo "   deploy key added; LAB_DEPLOY_KEY set in lab-admin"

echo "== Ruleset on main"
for id in $(gh api "repos/$REPO/rulesets" -q ".[] | select(.name==\"$RULESET\") | .id"); do
  gh api -X DELETE "repos/$REPO/rulesets/$id" >/dev/null && echo "   replaced the old ruleset"
done
gh api -X POST "repos/$REPO/rulesets" --input - >/dev/null <<JSON
{"name":"$RULESET","target":"branch","enforcement":"active",
 "conditions":{"ref_name":{"include":["~DEFAULT_BRANCH"],"exclude":[]}},
 "rules":[{"type":"pull_request","parameters":{"required_approving_review_count":1,
   "dismiss_stale_reviews_on_push":false,"require_code_owner_review":true,
   "require_last_push_approval":false,"required_review_thread_resolution":false}},
   {"type":"non_fast_forward"},{"type":"deletion"}],
 "bypass_actors":[{"actor_id":1,"actor_type":"OrganizationAdmin","bypass_mode":"always"},
                  {"actor_id":null,"actor_type":"DeployKey","bypass_mode":"always"}]}
JSON
echo "   ruleset active: 1 approval, code-owner review, no force push or deletion"

echo "== Checking the Copilot token"
if gh secret list -R "$REPO" --env copilot 2>/dev/null | grep -q COPILOT_GITHUB_TOKEN; then
  echo "   COPILOT_GITHUB_TOKEN is in the copilot environment"
else
  echo "   !! COPILOT_GITHUB_TOKEN is NOT in the copilot environment. Set it with:"
  echo "      gh secret set COPILOT_GITHUB_TOKEN -R $REPO --env copilot"
fi
if gh secret list -R "$REPO" 2>/dev/null | grep -q COPILOT_GITHUB_TOKEN; then
  echo "   !! A repository-level COPILOT_GITHUB_TOKEN also exists. Remove it, so only main can use the token:"
  echo "      gh secret delete COPILOT_GITHUB_TOKEN -R $REPO"
fi
echo "Done. Next: Actions > preflight > Run workflow."
