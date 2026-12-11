#!/bin/sh

# WorktreeCreate hook. Makes a task worktree: a home worktree at .claude/worktrees/<name> with child
# worktrees inside it, so the worktree mirrors the home layout and every relative path keeps working.
# The name decides which children are inside, and scripts/task-worktree.sh makes the worktree.
#
#   <child>-<rest>   that child only, on branch <rest>: the local branch when the child has one, else a
#                    new one tracking origin/<rest> when the remote has it, else a new one cut from the
#                    child's remote main branch. The longest child name that prefixes the name wins.
#   any other name   every child present in the home checkout the session runs in, each on a branch
#                    <name> cut from that copy's HEAD. A subagent's generated name lands here, which
#                    gives it the children of its parent session.
#
# The home worktree is on a branch <name>, cut from the session's home HEAD. An existing worktree is
# reopened: whatever is already there is left alone and only the missing parts are made.
#
# Claude Code serves `--worktree`, EnterWorktree and `isolation: worktree` through this one hook, and
# reads the last line of stdout as the worktree path. Everything else goes to stderr.

set -eu

exec 3>&1 1>&2

die() {
  echo "worktree-create: $*"
  exit 1
}

# A hook can inherit git's own variables, and they would aim every `git -C` below at one repository.
# shellcheck disable=SC2046
unset $(git rev-parse --local-env-vars)

input=$(cat)
name=$(printf '%s' "$input" | jq -r '.name // empty')
cwd=$(printf '%s' "$input" | jq -r '.cwd // empty')
[ -n "$name" ] || die 'no worktree name in the hook input'
[ -d "$cwd" ] || die "the session directory does not exist: $cwd"

common_dir() {
  git -C "$1" rev-parse --path-format=absolute --git-common-dir 2>/dev/null
}

# The checkout this script is in may be a worktree. The main home clone owns the worktrees.
here=$(cd "$(dirname "$0")/../.." && pwd -P)
home_common=$(common_dir "$here") || die "not in a git checkout: $here"
home=$(dirname "$home_common")

# The home checkout the session runs in, the main clone or a task worktree. `cwd` can be anywhere
# inside it, a child included, so climb out of every repository that is not home.
session_root() {
  dir=$1
  while top=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null); do
    if [ "$(common_dir "$top")" = "$home_common" ]; then
      printf '%s\n' "$top"
      return
    fi
    dir=$(dirname "$top")
  done
  printf '%s\n' "$home"
}

from=$(session_root "$cwd")
children=$("$here/scripts/children.sh" | cut -d ' ' -f 1)

picked=''
for child in $children; do
  case $name in
    "$child"-?*) [ "${#child}" -le "${#picked}" ] || picked=$child ;;
  esac
done

if [ -n "$picked" ]; then
  # The child comes from the main clone, whichever checkout the session runs in.
  session_head=$(git -C "$from" rev-parse --verify --quiet HEAD) || die "no commit is checked out in $from"
  exec "$here/scripts/task-worktree.sh" create "$name" --home-base "$session_head" "$picked:${name#"$picked"-}" >&3
fi

set --
for child in $children; do
  [ -e "$from/$child/.git" ] || continue
  set -- "$@" "$child:$name:HEAD"
done
exec "$here/scripts/task-worktree.sh" create "$name" --from "$from" "$@" >&3
