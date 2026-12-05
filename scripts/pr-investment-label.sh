#!/usr/bin/env bash
# Checks that a pull request has exactly one investment/ label: the rule of the
# org-wide check-labels CI job (label_check_shared.yml@master, read 2026-12-05).
# A label counts when its name starts with "investment/", case-sensitive, as in that job.
# Usage: bash scripts/pr-investment-label.sh <PR number>
# Run it from the PR's repository: gh picks the repo from the folder's git remote,
# or from GH_REPO when set. Exit 0 and 1 print the PR URL, so the repo shows.
# Exit code: 0 exactly one, 1 none or more than one (the labels are printed),
# 2 could not run: no PR number, or gh failed.

pr=$1
[[ $pr =~ ^[0-9]+$ ]] || {
  echo "usage: bash scripts/pr-investment-label.sh <PR number>" >&2; exit 2; }

# gh's exit code decides: when the filter fails, gh has already printed the URL.
out=$(gh pr view "$pr" --json url,labels --jq '.url, .labels[].name') || {
  echo "gh could not read PR $pr (folder: $PWD, GH_REPO: ${GH_REPO:-unset})" >&2; exit 2; }

url=${out%%$'\n'*}
[[ $url == https://* ]] || { echo "unexpected gh output for PR $pr: $out" >&2; exit 2; }

labels=$(tail -n +2 <<< "$out")
count=$(grep -c '^investment/' <<< "$labels")

if [ "$count" -eq 1 ]; then
  echo "$url: $(grep '^investment/' <<< "$labels")"; exit 0
fi
list=${labels//$'\n'/, }
echo "$url: $count investment/ labels, need exactly 1. Labels: ${list:-none} (rule: label_check_shared.yml@master, read 2026-12-05)"
exit 1
