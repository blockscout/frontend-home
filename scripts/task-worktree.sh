#!/bin/sh

# Makes and discards task worktrees. A task worktree is a home worktree at .claude/worktrees/<name> with
# child worktrees inside it, so it mirrors the home layout and every relative path keeps working. The
# worktree hooks go through this script, and so does a caller that owns the lifecycle of its worktrees, as
# Honk does for its workers.
#
#   task-worktree.sh create <name> [--lock <reason>] [--fetch] [--home-base <ref>] [--from <home checkout>]
#                           [<child spec>...]
#   task-worktree.sh discard <name>
#
# create
#
# The worktree holds exactly the children given, each by one spec:
#
#   <child>@<ref>             detached at the ref
#   <child>:<branch>          on the branch: the local one when the child has it, else a new one tracking
#                             origin/<branch> when the remote has it, else a new one cut from the child's
#                             remote main branch
#   <child>:<branch>:<base>   on the branch: the local one when the child has it, else a new one cut from
#                             the base, with no upstream
#
# The home worktree is on a branch <name>. The name picks no child and no branch of a child.
#
#   --lock <reason>     locks the home worktree and every child in it. A locked worktree is kept by the
#                       cleanup hook, however long it sits idle.
#   --fetch             fetches origin in every repository a new worktree is cut from, before any ref is
#                       read. A fetch that fails is not an error: the refs are read as they are.
#   --home-base <ref>   the commit the home branch is cut from. Default: the HEAD of the --from checkout.
#   --from <checkout>   the home checkout to take from, the main clone or a task worktree: the home branch
#                       is cut from its HEAD, each child is added from its copy of that child, so a `HEAD`
#                       in a spec is that copy's, and the .worktreeinclude files come from there.
#                       Default: the main clone.
#
# Everything that can be refused is refused before the first worktree is made. An existing worktree is
# reopened: whatever is already there is left alone, whatever the specs say, and only the missing parts
# are made. A failure after the first worktree leaves what was made, for another `create` to complete or
# a `discard` to remove.
#
# The last line of stdout is the worktree path, and a child is at <path>/<child>. Everything else goes to
# stderr.
#
# discard
#
# Removes the whole task worktree with no question asked: locks, uncommitted changes and commits that
# have not landed go with it. The child worktrees go first, then the home worktree, and with each the
# branch it was on, except a repository's main branch. Whether a worktree may go is the caller's
# decision. The cleanup hook decides by its proofs and then calls this.
#
# One branch goes that the worktree was not on. A task on home moves the home worktree to the task's
# branch, and the home branch <name> is left behind. It goes once the worktree is gone, when another
# branch of home holds its commit: deleting it loses a name. A branch <name> that alone holds its commit
# stays, and so does the one of a detached home worktree.
#
# stdout lists what went besides the worktrees, one `<child|home> branch <name>` per line. stderr has the
# commit each branch or detached checkout was at. A name with no worktree is not an error. When git
# refuses to remove a part, the rest of the children still go, the home worktree stays and the exit
# status is 1.

set -eu

# All of the script is in functions, so the shell has read it before `discard` deletes the worktree this
# copy may live in.
main() {
  # A caller can pass on git's own variables, and they would aim every `git -C` below at one repository.
  # shellcheck disable=SC2046
  unset $(git rev-parse --local-env-vars)

  # The checkout this script is in may be a worktree. The main home clone owns the worktrees.
  here=$(cd "$(dirname "$0")/.." && pwd -P)
  home_common=$(common_dir "$here") || die "not in a git checkout: $here"
  home=$(dirname "$home_common")

  mode=${1:-}
  [ $# -eq 0 ] || shift
  case $mode in
    create | discard) "$mode" "$@" ;;
    *) usage ;;
  esac
}

usage() {
  echo 'usage: task-worktree.sh create <name> [--lock <reason>] [--fetch] [--home-base <ref>] [--from <home checkout>] [<child spec>...]' >&2
  echo '       task-worktree.sh discard <name>' >&2
  exit 1
}

die() {
  echo "task-worktree: $*" >&2
  exit 1
}

common_dir() {
  git -C "$1" rev-parse --path-format=absolute --git-common-dir 2>/dev/null
}

admin_dir() {
  git -C "$1" rev-parse --absolute-git-dir 2>/dev/null
}

has_ref() {
  git -C "$1" show-ref --verify --quiet "$2"
}

# check-ref-format lets `HEAD` and a leading `-` through, and `worktree add -b` refuses both.
is_branch_name() {
  case $1 in
    -* | HEAD) return 1 ;;
  esac
  git check-ref-format "refs/heads/$1"
}

# commit_of <checkout> <ref>
commit_of() {
  git -C "$1" rev-parse --verify --quiet "$2^{commit}"
}

# The ref a new branch of a child is cut from.
remote_main() {
  if ref=$(git -C "$1" symbolic-ref --quiet refs/remotes/origin/HEAD); then
    printf '%s\n' "$ref"
    return
  fi
  for ref in refs/remotes/origin/main refs/remotes/origin/master; do
    if has_ref "$1" "$ref"; then
      printf '%s\n' "$ref"
      return
    fi
  done
  return 1
}

# The ref a repository's work lands on. Unlike remote_main it settles for a local branch: it only names
# the branch that is never deleted.
main_ref() {
  remote_main "$1" 2>/dev/null && return
  for ref in refs/heads/main refs/heads/master; do
    if has_ref "$1" "$ref"; then
      printf '%s\n' "$ref"
      return
    fi
  done
  return 1
}

# Sets children to the names in children.txt.
read_children() {
  listed=$("$here/scripts/children.sh") || die 'children.txt does not parse (scripts/children.sh)'
  children=$(printf '%s\n' "$listed" | cut -d ' ' -f 1)
}

# parse_spec <child spec>: sets child, form (detach, branch or cut), branch and base. A child name has
# no `:` and no `@`, and a ref has no `:`, so the first separator decides.
parse_spec() {
  branch=''
  base=''
  case $1 in
    *:*)
      child=${1%%:*}
      branch=${1#*:}
      form=branch
      case $branch in
        *:*)
          base=${branch#*:}
          branch=${branch%%:*}
          form=cut
          [ -n "$base" ] || die "no base in the child spec: $1"
          ;;
      esac
      [ -n "$branch" ] || die "no branch in the child spec: $1"
      ;;
    *@*)
      child=${1%%@*}
      base=${1#*@}
      form=detach
      [ -n "$base" ] || die "no ref in the child spec: $1"
      ;;
    *) die "a child spec is <child>@<ref>, <child>:<branch> or <child>:<branch>:<base>, got: $1" ;;
  esac
  [ -n "$child" ] || die "no child in the child spec: $1"
}

# Claude Code skips .worktreeinclude when a hook creates the worktree. Same contract here: a file is
# copied when it matches a pattern and is gitignored, so a tracked file is never duplicated.
copy_includes() {
  [ -f "$1/.worktreeinclude" ] || return 0
  git -C "$1" -c core.quotePath=false ls-files --others --ignored --exclude-from="$1/.worktreeinclude" |
    git -C "$1" -c core.quotePath=false check-ignore --stdin |
    while IFS= read -r file; do
      [ -f "$1/$file" ] && [ ! -L "$1/$file" ] && [ ! -e "$2/$file" ] || continue
      mkdir -p "$(dirname "$2/$file")"
      cp -p "$1/$file" "$2/$file"
    done
}

# After parse_spec. git checks a branch out in one worktree only, and would say so after the home
# worktree is made.
refuse_checked_out() {
  if git -C "$from/$child" worktree list --porcelain | grep -Fqx "branch refs/heads/$branch"; then
    die "the branch $branch of $child is checked out in another worktree: switch that one to another branch, or pick another name"
  fi
}

# After parse_spec: the child's worktree, unless it is already there.
add_child() {
  src="$from/$child"
  dest="$wt/$child"
  [ ! -e "$dest/.git" ] || return 0
  if [ "$form" = detach ]; then
    git -C "$src" worktree add --quiet --detach "$dest" "$base"
  elif has_ref "$src" "refs/heads/$branch"; then
    git -C "$src" worktree add --quiet "$dest" "$branch"
  elif [ "$form" = cut ]; then
    git -C "$src" worktree add --quiet --no-track -b "$branch" "$dest" "$base"
  elif has_ref "$src" "refs/remotes/origin/$branch"; then
    git -C "$src" worktree add --quiet --track -b "$branch" "$dest" "origin/$branch"
  else
    git -C "$src" worktree add --quiet --no-track -b "$branch" "$dest" "$(remote_main "$src")"
  fi
  copy_includes "$src" "$dest"
}

# lock_part <worktree>: a part that is already locked keeps its own reason.
lock_part() {
  [ -e "$(admin_dir "$1")/locked" ] || git -C "$1" worktree lock --reason "$lock" "$1"
}

create() {
  exec 3>&1 1>&2

  name=''
  named=false
  lock=''
  fetch=false
  home_base=''
  from=''
  # Each argument is taken off the front, and a child spec goes back on the end.
  left=$#
  while [ "$left" -gt 0 ]; do
    arg=$1
    shift
    left=$((left - 1))
    case $arg in
      --fetch) fetch=true ;;
      --lock | --home-base | --from)
        [ "$left" -gt 0 ] && [ -n "$1" ] || die "$arg needs a value"
        case $arg in
          --lock) lock=$1 ;;
          --home-base) home_base=$1 ;;
          --from) from=$1 ;;
        esac
        shift
        left=$((left - 1))
        ;;
      -*) die "unknown option: $arg" ;;
      *)
        if [ "$named" = false ]; then
          name=$arg
          named=true
        else
          set -- "$@" "$arg"
        fi
        ;;
    esac
  done

  [ -n "$name" ] || usage
  case $name in
    */*) die "a worktree name cannot contain a slash: $name" ;;
  esac
  is_branch_name "$name" || die "not usable as a branch name: $name"
  wt="$home/.claude/worktrees/$name"

  if [ -n "$from" ]; then
    [ -d "$from" ] || die "--from is not a directory: $from"
    from=$(cd "$from" && pwd -P)
    [ "$(common_dir "$from")" = "$home_common" ] && [ "$(git -C "$from" rev-parse --show-toplevel)" = "$from" ] ||
      die "--from is not a checkout of this home: $from"
  else
    from=$home
  fi

  read_children
  given=''
  for spec in "$@"; do
    parse_spec "$spec"
    printf '%s\n' "$children" | grep -Fqx -e "$child" || die "not a child in children.txt: $child"
    case " $given " in
      *" $child "*) die "the child $child is given twice" ;;
    esac
    given="$given $child"
    [ -e "$from/$child/.git" ] || die "the child $child is not cloned in $from (scripts/bootstrap.sh)"
    [ -z "$branch" ] || is_branch_name "$branch" || die "not usable as a branch name in $child: $branch"
  done

  if [ "$fetch" = true ]; then
    if [ -n "$home_base" ] && [ ! -e "$wt/.git" ]; then
      git -C "$home" fetch --quiet origin 2>/dev/null &
    fi
    for spec in "$@"; do
      parse_spec "$spec"
      [ -e "$wt/$child/.git" ] || git -C "$from/$child" fetch --quiet origin 2>/dev/null &
    done
    wait
  fi

  home_commit=''
  if [ ! -e "$wt/.git" ] && ! has_ref "$home" "refs/heads/$name"; then
    if [ -n "$home_base" ]; then
      home_commit=$(commit_of "$home" "$home_base") || die "home has no commit $home_base"
    else
      home_commit=$(commit_of "$from" HEAD) || die "no commit is checked out in $from"
    fi
  fi
  for spec in "$@"; do
    parse_spec "$spec"
    [ ! -e "$wt/$child/.git" ] || continue
    case $form in
      detach) commit_of "$from/$child" "$base" >/dev/null || die "$child has no commit $base" ;;
      branch)
        has_ref "$from/$child" "refs/heads/$branch" ||
          has_ref "$from/$child" "refs/remotes/origin/$branch" ||
          remote_main "$from/$child" >/dev/null ||
          die "$child has no remote main branch (origin/HEAD, origin/main, origin/master)"
        refuse_checked_out
        ;;
      cut)
        commit_of "$from/$child" "$base" >/dev/null || die "$child has no commit $base"
        refuse_checked_out
        ;;
    esac
  done

  if [ ! -e "$wt/.git" ]; then
    if [ -z "$home_commit" ]; then
      git -C "$home" worktree add --quiet "$wt" "$name"
    else
      git -C "$home" worktree add --quiet --no-track -b "$name" "$wt" "$home_commit"
    fi
  fi
  for spec in "$@"; do
    parse_spec "$spec"
    add_child
  done

  if [ -n "$lock" ]; then
    lock_part "$wt"
    for child in $children; do
      [ ! -e "$wt/$child/.git" ] || lock_part "$wt/$child"
    done
  fi

  printf '%s\n' "$wt" >&3
}

# prune_all: forgets every worktree whose directory is gone, in home and in each child.
prune_all() {
  git -C "$home" worktree prune 2>/dev/null || true
  for child in $children; do
    [ ! -e "$home/$child/.git" ] || git -C "$home/$child" worktree prune 2>/dev/null || true
  done
}

# remove_part <child|home> <repository> <worktree>: the worktree, then the branch it was on. The main
# branch is not a task branch, whatever checked it out.
remove_part() {
  branch=$(git -C "$3" symbolic-ref --short -q HEAD 2>/dev/null || true)
  tip=$(git -C "$3" rev-parse --verify -q HEAD 2>/dev/null || true)
  git -C "$2" worktree unlock "$3" 2>/dev/null || true
  git -C "$2" worktree remove --force "$3" >&2 || return 1
  if [ -z "$branch" ]; then
    [ -z "$tip" ] || echo "task-worktree: $1 was detached at $tip" >&2
    return 0
  fi
  if base=$(main_ref "$2") && [ "$branch" = "${base##*/}" ]; then
    return 0
  fi
  if git -C "$2" branch -D "$branch" >/dev/null 2>&1; then
    echo "task-worktree: $1 branch $branch was at $tip" >&2
    echo "$1 branch $branch"
  fi
}

# on_another_ref <repository> <branch> <commit>: whether a branch holds the commit, other than the given
# one and its remote copies. A pushed branch does not vouch for itself.
on_another_ref() {
  git -C "$1" for-each-ref --contains "$3" --format='%(refname)' refs/heads refs/remotes 2>/dev/null |
    awk -v branch="$2" '
      $0 == "refs/heads/" branch { next }
      /^refs\/remotes\// {
        name = $0
        sub(/^refs\/remotes\/[^\/]+\//, "", name)
        if (name == branch) next
      }
      { found = 1; exit }
      END { exit !found }
    '
}

# drop_left_branch <branch the home worktree was on>: the home branch named after the worktree, when the
# worktree had moved to another branch. Read after that branch is gone, so the commit it held is still on
# a branch when this one goes.
drop_left_branch() {
  [ -n "$1" ] && [ "$1" != "$name" ] || return 0
  tip=$(commit_of "$home" "refs/heads/$name") || return 0
  if base=$(main_ref "$home") && [ "$name" = "${base##*/}" ]; then
    return 0
  fi
  on_another_ref "$home" "$name" "$tip" || return 0
  if git -C "$home" branch -D "$name" >/dev/null 2>&1; then
    echo "task-worktree: home branch $name was at $tip" >&2
    echo "home branch $name"
  fi
}

discard() {
  [ $# -eq 1 ] || usage
  name=$1
  case $name in
    '' | . | .. | */*) die "not a worktree name: $name" ;;
  esac
  wt="$home/.claude/worktrees/$name"
  read_children

  # Not the worktree that is about to go.
  cd "$home"

  if [ ! -d "$wt" ]; then
    prune_all
    return 0
  fi
  wt=$(cd "$wt" && pwd -P)

  # Only a task worktree of this home: a linked worktree in .claude/worktrees, named by its root.
  [ "$(dirname "$wt")" = "$home/.claude/worktrees" ] &&
    [ "$(git -C "$wt" rev-parse --show-toplevel 2>/dev/null)" = "$wt" ] &&
    [ "$(common_dir "$wt")" = "$home_common" ] &&
    [ "$(admin_dir "$wt")" != "$home_common" ] ||
    die "not a task worktree of $home: $wt"

  refused=''
  for child in $children; do
    [ -e "$wt/$child/.git" ] || continue
    if common=$(common_dir "$wt/$child"); then
      repo=$(dirname "$common")
    else
      repo="$home/$child"
    fi
    remove_part "$child" "$repo" "$wt/$child" || refused="${refused:+$refused, }$child"
  done
  if [ -n "$refused" ]; then
    prune_all
    die "git refused to remove the child worktree of $refused"
  fi

  remove_part home "$home" "$wt" || die 'git refused to remove the home worktree'
  drop_left_branch "$branch"
  prune_all
}

main "$@"
