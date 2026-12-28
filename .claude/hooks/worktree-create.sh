#!/bin/sh

# WorktreeCreate hook. Makes a task worktree: a home worktree at .claude/worktrees/<name> with child
# worktrees inside it, so the worktree mirrors the home layout and every relative path keeps working.
# scripts/task-worktree.sh makes the worktree.
#
# The worktree holds every child that is cloned in the home checkout the session runs in, each detached.
# That checkout decides the commit:
#
#   the main clone    each child is at its remote main branch, fetched first. A fetch that fails is not
#                     an error: the branch is read as it is.
#   a task worktree   each child is at the commit its copy in that worktree is on. A subagent's worktree
#                     lands here, which gives it the commits of its parent session.
#
# The name picks no child and no branch of a child. A branch is cut later, in the children the work is in.
#
# The home worktree is on a branch <name>, cut from the session's home HEAD. An existing worktree is
# reopened: whatever is already there is left alone, branches included, and only the missing parts are
# made. A child it lost comes back detached, and its branch is still in the child's repository.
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

# The ref of a child's remote main branch.
remote_main() {
  if ref=$(git -C "$1" symbolic-ref --quiet refs/remotes/origin/HEAD 2>/dev/null); then
    printf '%s\n' "$ref"
    return
  fi
  for ref in refs/remotes/origin/main refs/remotes/origin/master; do
    if git -C "$1" show-ref --verify --quiet "$ref"; then
      printf '%s\n' "$ref"
      return
    fi
  done
  return 1
}

from=$(session_root "$cwd")
children=$("$here/scripts/children.sh" | cut -d ' ' -f 1)

set --
# Only the main clone has its git directory as the common one.
if [ "$(git -C "$from" rev-parse --absolute-git-dir)" = "$home_common" ]; then
  for child in $children; do
    [ -e "$from/$child/.git" ] || continue
    ref=$(remote_main "$from/$child") ||
      die "$child has no remote main branch (origin/HEAD, origin/main, origin/master)"
    set -- "$@" "$child@$ref"
  done
  exec "$here/scripts/task-worktree.sh" create "$name" --fetch "$@" >&3
fi

for child in $children; do
  [ -e "$from/$child/.git" ] || continue
  set -- "$@" "$child@HEAD"
done
exec "$here/scripts/task-worktree.sh" create "$name" --from "$from" "$@" >&3
