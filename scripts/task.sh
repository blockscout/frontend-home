#!/bin/sh

# Finds a task from the branches of the checkout this script is in, and cuts the branches of a task. The one
# statement of how a task's branches are named: the task skills go through this script.
#
#   task.sh resolve [--repository <name> | --task <lead>#<number>] [--ticket <NN>]
#   task.sh cut <lead>#<number> [<repository>...]
#
# A repository is named as in children.txt, and home is `frontend-home`. The lead is the repository of the
# task's issue. A task has one branch in each of its repositories:
#
#   the lead                     issue-<number>
#   any other task repository    <lead>-issue-<number>
#
# The whole name has to match, and <lead> has to be a repository. Any other branch names no task.
#
# resolve
#
# Reads home's branch and the branch of each child, and prints the task they name:
#
#   lead: <repository>
#   issue: <number>
#   task folder: <path>, or `none` for a task with no spec
#   spec: <path>, or `none`
#   spanning: yes, or `no` for a task in one repository
#   repository: <land order> <repository> <branch> <state> <owner>/<name> <checkout>
#   ticket: <NN> <repository> <checkout>
#
# There is one `repository:` line per task repository, in the land order. They are the rows of the
# `Task repositories` table of the spec. Without the table they are the lead and every repository on the
# task's other branch, and the land order is `-`. The state is `ok` on the branch of the line, `detached`,
# `on:<another branch>`, or `absent` when the checkout has no such child. <owner>/<name> is read off the
# origin URL, and is `none` without one.
#
#   --repository <name>      reads the branch of that repository alone
#   --task <lead>#<number>   names the task, and reads no branch
#   --ticket <NN>            adds the `ticket:` line: the `Repository` row of the ticket's header, or the
#                            lead when the header has none
#
# Home's own `issue-<number>` can be a worktree's name and no task. When the children name a task, it counts
# only with a task folder of that number in home.
#
# Exit status 2 means that no branch names a task. Status 1 is every other refusal, several tasks among them:
# name one with --repository or --task.
#
# cut
#
# Puts every task repository on its branch: the rows of the spec's table, or the lead alone, then each
# repository given. In each one:
#
#   already on the branch          left alone, whatever the branch holds
#   the branch exists              switched to, here or on the remote alone. It must hold no commit that the
#                                  remote main branch lacks
#   no such branch                 cut from the remote main branch, with no upstream
#   a child the worktree lacks     added on the branch, by task-worktree.sh
#
# Uncommitted changes move to the branch with the checkout. origin is fetched first, and a fetch that fails
# is not an error. Everything that can be refused is refused before the first switch, and stderr then has
# the repository, the branch and its commits. stdout has one line per repository:
#
#   <repository> <branch> <already|switched|cut|added> <checkout>

set -eu

home_name=frontend-home

main() {
  # A caller can pass on git's own variables, and they would aim every `git -C` below at one repository.
  # shellcheck disable=SC2046
  unset $(git rev-parse --local-env-vars)

  root=$(cd "$(dirname "$0")/.." && pwd -P)
  listed=$("$root/scripts/children.sh") || die 'children.txt does not parse (scripts/children.sh)'
  children=$(printf '%s\n' "$listed" | cut -d ' ' -f 1)

  mode=${1:-}
  [ $# -eq 0 ] || shift
  case $mode in
    resolve | cut) "task_$mode" "$@" ;;
    *) usage ;;
  esac
}

usage() {
  echo 'usage: task.sh resolve [--repository <name> | --task <lead>#<number>] [--ticket <NN>]' >&2
  echo '       task.sh cut <lead>#<number> [<repository>...]' >&2
  exit 1
}

die() {
  echo "task: $*" >&2
  exit 1
}

has_ref() {
  git -C "$1" show-ref --verify --quiet "$2"
}

is_number() {
  case $1 in
    '' | *[!0-9]*) return 1 ;;
  esac
}

is_repository() {
  [ "$1" = "$home_name" ] || printf '%s\n' "$children" | grep -Fqx -e "$1"
}

checkout_of() {
  if [ "$1" = "$home_name" ]; then
    printf '%s\n' "$root"
  else
    printf '%s\n' "$root/$1"
  fi
}

# A directory with no .git of its own would answer for the home checkout around it.
is_cloned() {
  [ -e "$(checkout_of "$1")/.git" ]
}

branch_of() {
  git -C "$1" branch --show-current 2>/dev/null || true
}

# The ref a new branch is cut from.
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

# parse_branch <repository> <its branch>: sets task_lead and task_number, or fails for a branch that names
# no task.
parse_branch() {
  case $2 in
    issue-*)
      is_number "${2#issue-}" || return 1
      task_lead=$1
      task_number=${2#issue-}
      ;;
    *-issue-*)
      is_number "${2##*-issue-}" || return 1
      is_repository "${2%-issue-*}" || return 1
      [ "${2%-issue-*}" != "$1" ] || return 1
      task_lead=${2%-issue-*}
      task_number=${2##*-issue-}
      ;;
    *) return 1 ;;
  esac
}

# parse_task <lead>#<number>: sets task_lead and task_number.
parse_task() {
  case $1 in
    *'#'*) ;;
    *) die "a task is <lead>#<number>, got: $1" ;;
  esac
  task_lead=${1%%#*}
  task_number=${1#*#}
  is_repository "$task_lead" || die "not home ($home_name) and not a child in children.txt: $task_lead"
  is_number "$task_number" || die "not an issue number: $task_number"
}

# folder_of <checkout> <number>: prints the task folder of that number, or nothing.
folder_of() {
  found_folder=''
  for candidate in "$1/.agents/tasks/$2"-*/; do
    [ -d "$candidate" ] || continue
    [ -z "$found_folder" ] || die "two task folders for #$2 in $1/.agents/tasks"
    found_folder=${candidate%/}
  done
  printf '%s\n' "$found_folder"
}

# Sets task_lead and task_number from the branches. $only narrows the read to one repository.
find_task() {
  named=''
  own=''
  for repository in $home_name $children; do
    [ -z "$only" ] || [ "$repository" = "$only" ] || continue
    is_cloned "$repository" || continue
    branch=$(branch_of "$(checkout_of "$repository")")
    [ -n "$branch" ] || continue
    parse_branch "$repository" "$branch" || continue
    if [ "$repository" = "$home_name" ] && [ "$task_lead" = "$home_name" ]; then
      own="$task_lead $task_number"
    else
      named="$named$task_lead $task_number
"
    fi
  done
  named=$(printf '%s' "$named" | sort -u)

  # Home's own `issue-<number>` may be the name of the worktree.
  if [ -n "$own" ]; then
    if [ -z "$named" ] || printf '%s\n' "$named" | grep -Fqx -e "$own" ||
      [ -n "$(folder_of "$root" "${own##* }")" ]; then
      named=$(printf '%s\n%s\n' "$named" "$own" | sed '/^$/d' | sort -u)
    fi
  fi

  if [ -z "$named" ]; then
    echo 'task: no branch names a task' >&2
    exit 2
  fi
  if [ "$(printf '%s\n' "$named" | grep -c .)" -gt 1 ]; then
    echo 'task: the branches name several tasks:' >&2
    printf '%s\n' "$named" | sed 's/ /#/; s/^/  /' >&2
    die 'name one with --repository <name> or --task <lead>#<number>'
  fi
  task_lead=${named%% *}
  task_number=${named##* }
}

# table_rows <spec.md>: prints `<land order> <repository> <branch>` for each row of the table.
table_rows() {
  awk '
    /^## / { inside = ($0 ~ /^## Task repositories[[:space:]]*$/); next }
    inside && /^\|/ {
      count = split($0, cell, "|")
      for (i = 1; i <= count; i++) gsub(/^[[:space:]`]+|[[:space:]`]+$/, "", cell[i])
      if (cell[2] == "Land order" || cell[2] ~ /^:?-+:?$/) next
      print cell[2], cell[3], cell[4]
    }
  ' "$1"
}

# Sets folder, spec and rows for the task in task_lead and task_number. A row is
# `<land order> <repository> <branch>`.
load_task() {
  is_cloned "$task_lead" || die "the lead $task_lead is not cloned in $root (scripts/bootstrap.sh)"
  lead_branch="issue-$task_number"
  other_branch="$task_lead-issue-$task_number"
  folder=$(folder_of "$(checkout_of "$task_lead")" "$task_number")
  spec=''
  [ -z "$folder" ] || [ ! -f "$folder/spec.md" ] || spec="$folder/spec.md"
  rows=''
  [ -z "$spec" ] || rows=$(table_rows "$spec")
  [ -z "$rows" ] || check_rows
}

# Refuses a table that does not follow the branch names above.
check_rows() {
  seen=''
  while read -r order name branch extra; do
    row="$order | $name | $branch${extra:+ $extra}"
    [ -z "$extra" ] && is_number "$order" && is_repository "$name" ||
      die "$spec: not a row of the Task repositories table: $row"
    if [ "$name" = "$task_lead" ]; then
      expected=$lead_branch
    else
      expected=$other_branch
    fi
    [ "$branch" = "$expected" ] || die "$spec: the branch of $name is $expected, got: $branch"
    case " $seen " in
      *" $name "*) die "$spec: $name is listed twice" ;;
    esac
    seen="$seen $name"
  done <<EOF
$rows
EOF
  case " $seen " in
    *" $task_lead "*) ;;
    *) die "$spec: the Task repositories table lacks the lead, $task_lead" ;;
  esac
}

is_listed() {
  printf '%s\n' "$rows" | awk -v name="$1" '$2 == name { found = 1 } END { exit !found }'
}

state_of() {
  if ! is_cloned "$1"; then
    echo absent
    return
  fi
  current=$(branch_of "$(checkout_of "$1")")
  if [ "$current" = "$2" ]; then
    echo ok
  elif [ -z "$current" ]; then
    echo detached
  else
    echo "on:$current"
  fi
}

# github_of <repository>: <owner>/<name> off the origin URL, in either of its forms.
github_of() {
  if ! is_cloned "$1" || ! url=$(git -C "$(checkout_of "$1")" remote get-url origin 2>/dev/null); then
    echo none
    return
  fi
  url=${url%.git}
  owner=${url%/*}
  printf '%s/%s\n' "${owner##*[/:]}" "${url##*/}"
}

print_ticket() {
  [ -n "$folder" ] || die "the task has no folder, so it has no ticket $ticket"
  ticket_dir=''
  for candidate in "$folder/tickets/$ticket"-*/; do
    [ -d "$candidate" ] || continue
    ticket_dir=${candidate%/}
  done
  [ -n "$ticket_dir" ] || die "no ticket $ticket in $folder/tickets"
  name=''
  if [ -f "$ticket_dir/spec.md" ]; then
    name=$(awk -F '|' '
      /^## / { exit }
      $2 ~ /^[[:space:]]*Repository[[:space:]]*$/ {
        gsub(/^[[:space:]`]+|[[:space:]`]+$/, "", $3)
        print $3
        exit
      }
    ' "$ticket_dir/spec.md")
  fi
  [ -n "$name" ] || name=$task_lead
  is_listed "$name" || die "ticket $ticket names a repository that is not a task repository: $name"
  printf 'ticket: %s %s %s\n' "$ticket" "$name" "$(checkout_of "$name")"
}

task_resolve() {
  only=''
  task=''
  ticket=''
  while [ $# -gt 0 ]; do
    case $1 in
      --repository | --task | --ticket)
        [ $# -ge 2 ] && [ -n "$2" ] || die "$1 needs a value"
        case $1 in
          --repository) only=$2 ;;
          --task) task=$2 ;;
          --ticket) ticket=$2 ;;
        esac
        shift 2
        ;;
      *) usage ;;
    esac
  done
  [ -z "$only" ] || [ -z "$task" ] || die '--repository and --task exclude each other'

  if [ -n "$task" ]; then
    parse_task "$task"
  else
    if [ -n "$only" ]; then
      is_repository "$only" || die "not home ($home_name) and not a child in children.txt: $only"
      is_cloned "$only" || die "$only is not cloned in $root (scripts/bootstrap.sh)"
    fi
    find_task
  fi
  load_task

  if [ -z "$rows" ]; then
    rows="- $task_lead $lead_branch"
    for repository in $home_name $children; do
      [ "$repository" != "$task_lead" ] && is_cloned "$repository" || continue
      [ "$(branch_of "$(checkout_of "$repository")")" = "$other_branch" ] || continue
      rows="$rows
- $repository $other_branch"
    done
  fi

  spanning=no
  [ "$(printf '%s\n' "$rows" | grep -c .)" -le 1 ] || spanning=yes

  printf 'lead: %s\n' "$task_lead"
  printf 'issue: %s\n' "$task_number"
  printf 'task folder: %s\n' "${folder:-none}"
  printf 'spec: %s\n' "${spec:-none}"
  printf 'spanning: %s\n' "$spanning"
  printf '%s\n' "$rows" | while read -r order name branch; do
    printf 'repository: %s %s %s %s %s %s\n' "$order" "$name" "$branch" "$(state_of "$name" "$branch")" \
      "$(github_of "$name")" "$(checkout_of "$name")"
  done
  [ -z "$ticket" ] || print_ticket
}

# plan_one <repository> <branch>: adds `<repository> <branch> <action>` to plan, and sets refused for a
# branch that cannot be taken.
plan_one() {
  if is_cloned "$1"; then
    refs=$(checkout_of "$1")
  else
    # A child's worktree shares its refs with the child in the main clone.
    [ "$root" != "$home_main" ] && [ -e "$home_main/$1/.git" ] ||
      die "$1 is not cloned in $root (scripts/bootstrap.sh)"
    [ "$(dirname "$root")" = "$home_main/.claude/worktrees" ] ||
      die "$1 is not in $root, and $root is not a task worktree to add it to"
    refs="$home_main/$1"
  fi
  git -C "$refs" fetch --quiet origin 2>/dev/null </dev/null ||
    echo "task: could not fetch $1, so its refs are read as they are" >&2

  if is_cloned "$1" && [ "$(branch_of "$refs")" = "$2" ]; then
    plan="$plan$1 $2 already
"
    return
  fi

  base=$(remote_main "$refs") || die "$1 has no remote main branch (origin/HEAD, origin/main, origin/master)"
  if has_ref "$refs" "refs/heads/$2"; then
    tip=$2
    action=switched
  elif has_ref "$refs" "refs/remotes/origin/$2"; then
    tip="origin/$2"
    action=tracked
  else
    tip=''
    action=cut
  fi
  if git -C "$refs" worktree list --porcelain | grep -Fqx "branch refs/heads/$2"; then
    refused=true
    echo "task: $1: the branch $2 is checked out in another worktree" >&2
  elif [ -n "$tip" ] && [ "$(git -C "$refs" rev-list --count "$base..$tip")" != 0 ]; then
    refused=true
    echo "task: $1: the branch $tip holds commits that ${base#refs/remotes/} lacks:" >&2
    git -C "$refs" log --oneline "$base..$tip" | sed 's/^/  /' >&2
  fi
  is_cloned "$1" || action=added
  plan="$plan$1 $2 $action
"
}

# cut_one <repository> <branch> <action>
cut_one() {
  dir=$(checkout_of "$1")
  case $3 in
    already) ;;
    switched) git -C "$dir" switch --quiet "$2" </dev/null ;;
    tracked) git -C "$dir" switch --quiet --track -c "$2" "origin/$2" </dev/null ;;
    cut) git -C "$dir" switch --quiet --no-track -c "$2" "$(remote_main "$dir")" </dev/null ;;
    added) "$root/scripts/task-worktree.sh" create "$(basename "$root")" "$1:$2" >/dev/null </dev/null ;;
  esac
  action=$3
  [ "$action" != tracked ] || action=switched
  printf '%s %s %s %s\n' "$1" "$2" "$action" "$dir"
}

task_cut() {
  [ $# -ge 1 ] || usage
  parse_task "$1"
  shift
  load_task
  [ -n "$rows" ] || rows="- $task_lead $lead_branch"
  for repository in "$@"; do
    is_repository "$repository" || die "not home ($home_name) and not a child in children.txt: $repository"
    is_listed "$repository" || rows="$rows
- $repository $other_branch"
  done

  home_main=$(dirname "$(git -C "$root" rev-parse --path-format=absolute --git-common-dir)")
  plan=''
  refused=false
  while read -r order name branch; do
    plan_one "$name" "$branch"
  done <<EOF
$rows
EOF
  [ "$refused" = false ] || die 'nothing was cut'

  while read -r name branch action; do
    [ -n "$name" ] || continue
    cut_one "$name" "$branch" "$action"
  done <<EOF
$plan
EOF
}

main "$@"
