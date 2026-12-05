#!/usr/bin/env bash
# Prints one hash for the working tree as it is now: tracked files with their
# uncommitted edits, plus new untracked files. Ignored files do not count.
# Equal hashes mean equal content, so a revert can be checked against the hash
# taken before the change, and evidence can name the exact code it ran on.
# Usage: bash scripts/tree-id.sh [folder]   (default: the current folder)
#
# It stages into a copy of the index, so the real index and the files stay
# untouched. Like `git add`, it writes blob and tree objects to .git; nothing
# refers to them, and `git gc` removes them later.
# Exit code: 0 with the hash on stdout, 2 when the folder is not a git work tree.

dir=${1:-.}
git -C "$dir" rev-parse --is-inside-work-tree >/dev/null 2>&1 || {
  echo "not a git work tree: $dir" >&2; exit 2; }

index=$(git -C "$dir" rev-parse --path-format=absolute --git-path index)
tmp=$(git -C "$dir" rev-parse --path-format=absolute --git-path "tree-id-index.$$")
trap 'rm -f "$tmp"' EXIT

# The copy keeps git's file cache, so only changed files are read again.
# A new repo has no index yet; git then builds one from nothing.
[ -f "$index" ] && cp "$index" "$tmp"
GIT_INDEX_FILE=$tmp git -C "$dir" add -A || exit 2
GIT_INDEX_FILE=$tmp git -C "$dir" write-tree || exit 2
