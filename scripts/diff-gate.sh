#!/usr/bin/env bash
# Says, for each review anchor, whether a unified diff changed that line and whether
# GitHub can anchor an inline comment there. Review-flow uses it in phase 3 to place
# findings and in phase 5 to check every inline comment before the pending review.
# Usage: bash scripts/diff-gate.sh <diff-file> <anchor>...
# An anchor is path:line, path:start-end, or either with :LEFT for the old side (a deleted
# line, numbered as in the old file). The path is the one GitHub uses: the new path, or the
# old one for a deleted file. Verdicts, one line per anchor:
#   changed   a line in it was added (or, with :LEFT, removed)
#   context   inside a hunk but unchanged: GitHub can anchor it, the diff did not change it
#   outside   in a changed file but not inside one hunk; the nearest hunk is named
#   no-file   the file is not in the diff (a renamed file names its new path)
# Each anchorable anchor also prints "payload<TAB>path<TAB>line<TAB>side", plus
# "<TAB>start_line<TAB>start_side" for a range, to build the review's comments[] from.
# A path quoted in the diff (non-ASCII names) is not unescaped, so it reports no-file.
# Exit code: 0 every anchor can be anchored, 1 one or more cannot, 2 could not run (no
# anchors, unreadable or empty diff, no "diff --git" line, malformed anchor), 127 no awk.
# A rename takes both paths from the "diff --git" line, so a path holding " b/" breaks it.

diff=$1
[ $# -ge 2 ] || { echo "usage: bash scripts/diff-gate.sh <diff-file> <anchor>..." >&2; exit 2; }

awk '
function header_path(s,   p) {  # "a/x", "b/x" or "/dev/null"; git ends a path holding a space with a tab
  sub(/\t.*$/, "", s)
  if (s == "/dev/null") return ""
  if (s ~ /^"/) quoted = 1
  return substr(s, 3)
}
function hunk_of(f, line, side,   k, s, l) {
  for (k = 1; k <= hn[f]; k++) {
    s = (side == "LEFT") ? hso[f, k] : hsn[f, k]; l = (side == "LEFT") ? hlo[f, k] : hln[f, k]
    if (line >= s && line < s + l) return k
  }
  return 0
}
function label(f, k, side) { return (side == "LEFT") ? "-" hso[f, k] "," hlo[f, k] : "+" hsn[f, k] "," hln[f, k] }
BEGIN {
  for (i = 2; i < ARGC; i++) {
    a = orig = ARGV[i]; ARGV[i] = ""; side = "RIGHT"
    if (a ~ /:(LEFT|RIGHT)$/) { side = substr(a, length(a) - (a ~ /LEFT$/ ? 3 : 4)); a = substr(a, 1, length(a) - length(side) - 1) }
    c = a; sub(/:[0-9]+(-[0-9]+)?$/, "", c)
    r = substr(a, length(c) + 2)
    if (c == "" || c == a || r !~ /^[0-9]+(-[0-9]+)?$/) { print "malformed anchor: " orig > "/dev/stderr"; bad = 1; continue }
    n++; AN[n] = (side == "RIGHT") ? a : a ":" side; AP[n] = c; AS[n] = side
    split(r, ab, "-"); AA[n] = ab[1] + 0; AB[n] = (ab[2] == "" ? ab[1] : ab[2]) + 0
    if (AA[n] > AB[n]) { t = AA[n]; AA[n] = AB[n]; AB[n] = t }
  }
  if (bad) { stop = 1; exit 2 }
}
{ sub(/\r$/, "") }
/^diff --git / {
  f++; hdr = 1
  s = substr($0, 14); k = index(s, " b/")
  old[f] = substr(s, 1, k - 1); new[f] = substr(s, k + 3)
  next
}
f && hdr && /^--- /         { old[f] = header_path(substr($0, 5)); next }
f && hdr && /^\+\+\+ /      { new[f] = header_path(substr($0, 5)); next }
f && /^@@ / {
  hdr = 0
  split($2, o, ","); split($3, m, ",")
  k = ++hn[f]
  hso[f, k] = substr(o[1], 2) + 0; hlo[f, k] = (o[2] == "" ? 1 : o[2] + 0)
  hsn[f, k] = substr(m[1], 2) + 0; hln[f, k] = (m[2] == "" ? 1 : m[2] + 0)
  lo = hso[f, k]; ln = hsn[f, k]
  next
}
# The header rules need hdr, so after the first @@ a removed "-- x" is content, not a "---" header.
f {
  ch = substr($0, 1, 1)
  if (ch == "+")       added[f, ln++] = 1
  else if (ch == "-")  removed[f, lo++] = 1
  else if (ch != "\\") { lo++; ln++ }
}
END {
  if (stop) exit 2
  if (!f) { print "no \"diff --git\" line in the diff" > "/dev/stderr"; exit 2 }
  for (g = 1; g <= f; g++) {
    key[g] = (new[g] != "") ? new[g] : old[g]
  }
  fail = 0
  for (i = 1; i <= n; i++) {
    p = AP[i]; side = AS[i]; a = AA[i]; b = AB[i]; g = 0
    for (h = 1; h <= f; h++) if (key[h] == p) g = h
    if (!g) {
      why = "not in the diff"
      for (h = 1; h <= f; h++) if (old[h] == p && new[h] != "") why = "renamed: use the new path " new[h]
      if (quoted) why = why "; a path in the diff is quoted (non-ASCII) and cannot match"
      printf "%s  no-file  %s\n", AN[i], why; fail = 1; continue
    }
    if (side == "RIGHT" && new[g] == "") { printf "%s  outside  the file was deleted: cite the old line as %s:%s:LEFT\n", AN[i], p, a; fail = 1; continue }
    if (!hn[g]) { printf "%s  outside  no text hunks (binary, mode or rename only)\n", AN[i]; fail = 1; continue }
    ka = hunk_of(g, a, side); kb = hunk_of(g, b, side)
    if (ka && ka == kb) {
      changed = 0
      for (x = a; x <= b; x++) if ((side == "LEFT") ? ((g, x) in removed) : ((g, x) in added)) changed = 1
      printf "%s  %s  hunk %s\n", AN[i], (changed ? "changed" : "context"), label(g, ka, side)
      pay = pay sprintf("payload\t%s\t%d\t%s", p, b, side) (a < b ? sprintf("\t%d\t%s", a, side) : "") "\n"
      continue
    }
    if (ka || kb) { printf "%s  outside  start and end are in different hunks\n", AN[i]; fail = 1; continue }
    best = 0; bd = -1
    for (k = 1; k <= hn[g]; k++) {
      s = (side == "LEFT") ? hso[g, k] : hsn[g, k]; l = (side == "LEFT") ? hlo[g, k] : hln[g, k]
      d = (a < s) ? s - a : a - (s + (l > 0 ? l : 1) - 1)
      if (bd < 0 || d < bd) { bd = d; best = k }
    }
    printf "%s  outside  nearest hunk %s, %d lines away\n", AN[i], label(g, best, side), bd; fail = 1
  }
  printf "%s", pay
  exit fail
}' "$diff" "${@:2}"
