#!/usr/bin/env bash
# Reports the outcome of a deployment as a GitHub issue.
#
#   BUILD_RESULT=... DEPLOY_RESULT=... scripts/report-deploy.sh
#
# A failure opens one issue, assigned to the repository owner, or comments on
# the open one. The next successful deployment closes it. Refresh dispatches
# deployments as github-actions[bot], so GitHub notifies nobody by itself.

set -euo pipefail

: "${GH_TOKEN:?}" "${GITHUB_REPOSITORY:?}" "${GITHUB_RUN_ID:?}"
: "${BUILD_RESULT:?}" "${DEPLOY_RESULT:?}"

title='Deployment of the landing page failed'
run_url="${GITHUB_SERVER_URL:-https://github.com}/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID"

# Only issues this workflow opened itself, never one a person wrote.
issue=$(gh api --method GET "repos/$GITHUB_REPOSITORY/issues" \
  -f state=open -f 'creator=github-actions[bot]' -F per_page=100 \
  --jq "[.[] | select(.pull_request == null and .title == \"$title\") | .number][0] // empty")

if [[ "$BUILD_RESULT" == success && "$DEPLOY_RESULT" == success ]]; then
  if [[ -n "$issue" ]]; then
    gh issue close "$issue" --repo "$GITHUB_REPOSITORY" \
      --comment "Deployed successfully again: $run_url"
  else
    echo 'deployment succeeded, no open report'
  fi
  exit 0
fi

body="Run: $run_url

| Job | Result |
| --- | --- |
| build | $BUILD_RESULT |
| deploy | $DEPLOY_RESULT |

Until a deployment succeeds, the public page may keep outdated content and release numbers. If the audit step failed, look for a new advisory first."

if [[ -n "$issue" ]]; then
  gh issue comment "$issue" --repo "$GITHUB_REPOSITORY" --body "Failed again.

$body"
else
  gh issue create --repo "$GITHUB_REPOSITORY" --title "$title" \
    --assignee "${GITHUB_REPOSITORY%%/*}" \
    --body "$body

The next successful deployment closes this issue."
fi
