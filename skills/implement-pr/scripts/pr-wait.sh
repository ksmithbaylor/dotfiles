#!/usr/bin/env bash
# Waits on a pull request until something needs attention, then prints its
# state and exits 0. Something needs attention when either:
#   - the AI reviewer has posted a verdict on the head commit (unless
#     --verdict-seen names that commit), or
#   - CI has settled on the head commit: no check is pending apart from the
#     ignored ones, which wait for a human (unless --ci-seen names that commit).
# Exits 2 at the timeout with the state as it stood.
#
# Usage, from the repository's directory:
#   pr-wait.sh <pr> [--timeout <seconds>] [--verdict-seen <sha>] [--ci-seen <sha>]
#
# Environment:
#   AI_REVIEWER    login of the AI reviewer, a regex (default circle-pr-review)
#   IGNORE_CHECKS  checks that wait for a human, a regex (default bot-pr-review-policy)
#   POLL           seconds between polls (default 45)
set -uo pipefail

pr=${1:?usage: pr-wait.sh <pr> [--timeout s] [--verdict-seen sha] [--ci-seen sha]}
shift
timeout=540 verdict_seen='' ci_seen=''
while (($#)); do
  case $1 in
    --timeout) timeout=$2; shift 2 ;;
    --verdict-seen) verdict_seen=$2; shift 2 ;;
    --ci-seen) ci_seen=$2; shift 2 ;;
    *) echo "unknown argument $1" >&2; exit 64 ;;
  esac
done
reviewer=${AI_REVIEWER:-circle-pr-review}
ignore=${IGNORE_CHECKS:-bot-pr-review-policy}
poll=${POLL:-45}
repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner) || exit 1
deadline=$((SECONDS + timeout))

# Retries gh calls through transient network errors, so an empty answer is
# never mistaken for "nothing pending".
gh_retry() {
  local out attempt
  for attempt in 1 2 3 4 5; do
    if out=$("$@" 2>/dev/null); then printf '%s' "$out"; return 0; fi
    sleep $((attempt * 5))
  done
  return 1
}

# The latest verdict on head: "approved <url>", "not_approved <url>" or "none".
verdict_on() {
  local head=$1
  gh_retry gh api --paginate "repos/$repo/issues/$pr/comments" --jq "
    .[] | select(.user.login | test(\"$reviewer\"))
    | (.body | capture(\"ai-pr-review-verdict: (?<j>\\\\{.*?\\\\}) -->\").j | fromjson) as \$v
    | select(\$v.head_sha == \"$head\")
    | (if \$v.approved then \"approved\" else \"not_approved\" end) + \" \" + .html_url" | tail -1
}

# CI on head, ignoring the human-gated checks: "pending <names>", "failed <names>" or "passed".
ci_state() {
  local checks
  checks=$(gh_retry gh pr checks "$pr" --json name,bucket --jq "[.[] | select(.name | test(\"$ignore\") | not)]") || return 1
  local pending failed
  pending=$(jq -r '[.[] | select(.bucket == "pending") | .name] | join(", ")' <<<"$checks")
  failed=$(jq -r '[.[] | select(.bucket == "fail" or .bucket == "cancel") | .name] | join(", ")' <<<"$checks")
  if [[ -n $pending ]]; then echo "pending $pending"
  elif [[ -n $failed ]]; then echo "failed $failed"
  elif [[ $(jq length <<<"$checks") == 0 ]]; then echo "pending (no checks yet)"
  else echo passed
  fi
}

while :; do
  head=$(gh_retry gh pr view "$pr" --json headRefOid --jq .headRefOid) || { echo "can't read PR $pr" >&2; exit 1; }
  verdict=$(verdict_on "$head") || verdict=''
  ci=$(ci_state) || ci='pending (gh unreachable)'
  [[ -z $verdict ]] && verdict=none

  report() {
    echo "head=$head"
    echo "verdict=$verdict"
    echo "ci=$ci"
  }
  if [[ $verdict != none && $verdict_seen != "$head" ]]; then report; echo "event=verdict"; exit 0; fi
  if [[ $ci != pending* && $ci_seen != "$head" ]]; then report; echo "event=ci"; exit 0; fi
  if ((SECONDS >= deadline)); then report; echo "event=timeout"; exit 2; fi
  sleep "$poll"
done
