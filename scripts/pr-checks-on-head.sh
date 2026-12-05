#!/usr/bin/env bash
# Did the build and E2E checks run, and pass, on the PR's head commit, not only on
# the commit before the latest base merge?
# Usage: bash scripts/pr-checks-on-head.sh <PR number>   (run from the PR's repository)
#
# The checks that must run are named per repository in ~/.claude/bgw/checks/<repo>,
# <repo> being the main checkout's folder name, as in the bgw flows. One name per
# line, the `name` field of `gh pr checks <n> --json name` (the terminal table adds
# the workflow and event). Blank lines and lines starting with # are skipped.
#
# `gh pr checks` keeps the newest run of each check and includes commit statuses.
# A named check must be on the head with state SUCCESS. Any other check passes as
# SUCCESS, SKIPPED or NEUTRAL; anything else, still running included, is a finding.
# A run started with `gh workflow run` is not seen. Every outcome lists the checks.
# Exit code: 0 passed, 1 a finding, 2 could not run (bad argument, gh failed, or no
# check names for this repository).

n=$1
[[ $n =~ ^[0-9]+$ ]] || { echo "usage: bash scripts/pr-checks-on-head.sh <PR number>" >&2; exit 2; }

head=$(gh pr view "$n" --json headRefOid --jq .headRefOid) || exit 2

err=$(mktemp)
trap 'rm -f "$err"' EXIT
checks=$(gh pr checks "$n" --json name,state --jq '.[] | [.state, .name] | @tsv' 2>"$err")
rc=$?
cat "$err" >&2
if [ "$rc" -ne 0 ]; then
  # gh exits 1 both for "no checks" and for real errors; only the text tells them apart.
  grep -q 'no checks reported' "$err" || exit 2
  checks=
fi

common=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)
if [ -n "$common" ]; then repo=$(basename "$(dirname "$common")"); else repo=$(basename "$PWD"); fi
file=$HOME/.claude/bgw/checks/$repo
names=
[ -f "$file" ] && names=$(sed -e 's/[[:space:]]*$//' -e '/^#/d' -e '/^$/d' "$file")

title="PR $n head ${head:0:9}"
list() {
  local count
  count=$(grep -c . <<< "$checks")
  if [ "$count" -eq 0 ]; then echo "No checks on the head."; return; fi
  echo "Checks on the head ($count):"
  awk -F'\t' 'NF { print $1 "  " $2 }' <<< "$checks"
}

if [ -z "$names" ]; then
  echo "$title: check names not set for $repo: add them to $file"
  list; exit 2
fi

# Whole-field match on the tab-split name: check names hold spaces and slashes.
findings=$(awk -F'\t' '
  NR == FNR { named[$0] = 1; order[++k] = $0; next }
  NF {
    seen[$2] = 1
    if ($2 in named) { if ($1 != "SUCCESS") print $1 "  " $2 }
    else if ($1 != "SUCCESS" && $1 != "SKIPPED" && $1 != "NEUTRAL") print $1 "  " $2
  }
  END { for (i = 1; i <= k; i++) if (!(order[i] in seen)) print "MISSING  " order[i] }
' <(printf '%s\n' "$names") <(printf '%s\n' "$checks"))

if [ -z "$findings" ]; then
  echo "$title: passed, named checks: $(awk 'NR > 1 { printf ", " } { printf "%s", $0 }' <<< "$names")"
  list; exit 0
fi
echo "$title: not passed ($(grep -c . <<< "$findings")):"
printf '%s\n' "$findings"
list; exit 1
