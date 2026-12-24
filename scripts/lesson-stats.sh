#!/usr/bin/env bash
# For each lesson in lessons.md: how often /bgw-task-flow 2b asked it, how often it
# raised a finding, and how many asks since its last finding. A lesson asked LIMIT
# times since its last finding (or since it was added) is marked DELETE?.
# Usage: bash scripts/lesson-stats.sh [lessons-file] [analyses-folder]
#
# It reads the 2b lesson lines, one per lesson per challenge round:
#   - lesson (<source>): <finding id> - <why>
#   - lesson (<source>): does not apply - <why>
#   - lesson (<source>): not asked - <why>
# <source> is the lesson's parenthesis in lessons.md. Analysis files are read oldest
# first by modification time, lines in file order. "not asked" is not counted.
# Only a finding id (B1, W2, N3, C4, R5) is a hit. Any other status, such as
# "does not apply" or a question id like Q1, counts as asked without a hit.

lessons=${1:-$HOME/.claude/bgw/lessons.md}
dir=${2:-$HOME/.claude/analyses}
limit=30

[ -f "$lessons" ] || { echo "No lessons file: $lessons"; exit 0; }
[ -d "$dir" ] || { echo "No analyses folder: $dir" >&2; exit 2; }

# One grep over all files, one awk over its output: a process per file and lesson took
# minutes on Windows.
find "$dir" -name '*.md' -type f -printf '%T@ %p\n' | sort -n | cut -d' ' -f2- |
  tr '\n' '\0' | xargs -0 -r grep -hF -- '- lesson (' |
  LESSONS=$lessons awk -v limit="$limit" '
    BEGIN {
      while ((getline line < ENVIRON["LESSONS"]) > 0) {
        sub(/\r$/, "", line)
        if (substr(line, 1, 2) != "- ") continue
        n++
        if (match(line, /\([^()]*\)[ \t]*$/)) {
          src[n] = substr(line, RSTART + 1)
          sub(/\)[ \t]*$/, "", src[n])
        } else bad[n] = line
      }
    }
    {
      sub(/\r$/, "")
      for (i = 1; i <= n; i++) {
        if (i in bad) continue
        key = "- lesson (" src[i] "): "
        if (index($0, key) != 1) continue
        status = substr($0, length(key) + 1)
        if (index(status, "not asked") == 1) continue
        asked[i]++
        if (status ~ /^[BWNCR][0-9]/) { hits[i]++; since[i] = 0 } else since[i]++
      }
    }
    END {
      for (i = 1; i <= n; i++) {
        if (i in bad) { print "NO SOURCE  " bad[i]; continue }
        printf "%-7s asked %d, hits %d, since last hit %d  (%s)\n", (since[i] >= limit ? "DELETE?" : "keep"), asked[i], hits[i], since[i], src[i]
      }
    }'
