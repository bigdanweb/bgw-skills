#!/usr/bin/env bash
# Prints every review comment on a pull request, for review-flow phase 2: each review
# thread with all its comments (GraphQL reviewThreads, paged), then the review bodies and
# the Conversation tab's comments (REST, paged). REST review comments alone stop at 30 per
# page and cannot tell a resolved thread from an open one.
# Usage: bash scripts/review-threads.sh <PR URL | owner/repo#number>
# A bare number is refused: gh would read that number's PR in the current folder's repo.
# The first line is the PR's URL, so the repository shows, also when there are no threads.
# Marks: [bot] a bot account, [mine] the gh user, [pending] part of a review not yet
# submitted, @<sha> the commit the comment was written on.
# Exit code: 0 printed, 2 could not run (bad argument, gh failed, unexpected output),
# 127 gh or awk not found.

ref=$1
if [[ $ref =~ ^https://github\.com/([^/]+)/([^/]+)/pull/([0-9]+)([/?#].*)?$ ]] ||
   [[ $ref =~ ^([^/[:space:]]+)/([^/#[:space:]]+)#([0-9]+)$ ]]; then
  owner=${BASH_REMATCH[1]} repo=${BASH_REMATCH[2]} pr=${BASH_REMATCH[3]}
else
  echo "usage: bash scripts/review-threads.sh <PR URL | owner/repo#number>" >&2; exit 2
fi

query='query($owner: String!, $repo: String!, $number: Int!, $endCursor: String) {
  viewer { login }
  repository(owner: $owner, name: $repo) { pullRequest(number: $number) {
    url headRefOid
    reviewThreads(first: 100, after: $endCursor) {
      pageInfo { hasNextPage endCursor }
      nodes { isResolved isOutdated path line originalLine
        comments(first: 100) { totalCount nodes {
          author { login __typename } state url body originalCommit { oid } } } } } } } }'
# gh has no local jq, so --jq only flattens fields to rows; awk below makes every decision.
threads='.data.viewer.login as $v | .data.repository.pullRequest as $p | (["VIEWER", $v] | @tsv), (["PR", $p.url, $p.headRefOid] | @tsv), ($p.reviewThreads.nodes[] | (["THREAD", (.isResolved | tostring), (.isOutdated | tostring), .path, (.line // "" | tostring), (.originalLine // "" | tostring), (.comments.totalCount | tostring), (.comments.nodes | length | tostring)] | @tsv), (.comments.nodes[] | ["C", (.author.login // "ghost"), (.author.__typename // ""), (.state // ""), (.originalCommit.oid // ""), .url, (.body // "")] | @tsv))'
reviews='.[] | select((.body // "") != "") | ["REVIEW", (.user.login // "ghost"), (.user.type // ""), (.state // ""), (.commit_id // ""), .html_url, .body] | @tsv'
convo='.[] | ["CONVO", (.user.login // "ghost"), (.user.type // ""), "", "", .html_url, (.body // "")] | @tsv'

fetch() {  # fetch <what> <gh args...>: output in $out; exits 127 or 2 when gh fails
  local what=$1; shift
  out=$(gh "$@"); local rc=$?
  [ $rc -eq 127 ] && exit 127
  [ $rc -eq 0 ] || { echo "gh could not read the $what of $owner/$repo#$pr" >&2; exit 2; }
}
fetch "review threads" api graphql --paginate -f owner="$owner" -f repo="$repo" -F number="$pr" -f query="$query" --jq "$threads"
rows=$out
fetch "review bodies" api --paginate "repos/$owner/$repo/pulls/$pr/reviews" --jq "$reviews"
rows+=$'\n'$out
fetch "Conversation comments" api --paginate "repos/$owner/$repo/issues/$pr/comments" --jq "$convo"
rows+=$'\n'$out

printf '%s\n' "$rows" | awk -F '\t' '
# Undo @tsv escapes; the placeholder keeps an escaped backslash before "n" from becoming a newline.
function unescape(s) { gsub(/\\\\/, "\001", s); gsub(/\\n/, "\n", s); gsub(/\\t/, "\t", s); gsub(/\\r/, "", s); gsub(/\001/, "\\", s); return s }
function body(s,   b) { b = unescape(s); gsub(/\n/, "\n      ", b); return b }
function who(login, type, state, sha,   t) {
  sub(/\[bot\]$/, "", login); t = login
  if (type == "Bot") t = t " [bot]"
  if (login == viewer) t = t " [mine]"
  if (state == "PENDING") t = t " [pending]"
  if (sha != "") t = t " @" substr(sha, 1, 8)
  return t
}
# --paginate repeats these two rows on every page, with the same values.
$1 == "VIEWER" { viewer = $2; next }
$1 == "PR"     { url = $2; head = $3; next }
$1 == "THREAD" {
  n++; first = 1
  where = $4 ":" ($5 != "" ? $5 : $6 " (original line)")
  out = out sprintf("\nthread %d: %s%s, %s\n", n, ($2 == "true" ? "resolved" : "open"), ($3 == "true" ? ", outdated" : ""), where)
  if ($8 + 0 < $7 + 0) out = out sprintf("  WARNING: %d comments, %d fetched\n", $7, $8)
  next
}
$1 == "C"      { if (first) { out = out "  " $6 "\n"; first = 0 }; out = out "  - " who($2, $3, $4, $5) ": " body($7) "\n"; next }
$1 == "REVIEW" { nr++; rv = rv "  - " who($2, $3, $4, $5) ": " body($7) "\n    " $6 "\n"; next }
$1 == "CONVO"  { nc++; cv = cv "  - " who($2, $3, $4, $5) ": " body($7) "\n    " $6 "\n"; next }
NF             { bad = bad "\n  " substr($0, 1, 80) }
END {
  if (url == "" || viewer == "" || bad != "") {
    print "unexpected gh output: " (url == "" ? "no PR row" : viewer == "" ? "no viewer row" : "unknown rows:" bad) > "/dev/stderr"; exit 2
  }
  print url; print "head " head; print "viewer " viewer
  printf "threads: %d\n%s", n, out
  printf "\nreview bodies: %d\n%s", nr, rv
  printf "\nconversation: %d\n%s", nc, cv
}'
