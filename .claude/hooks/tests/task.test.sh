#!/bin/sh

# Runs scripts/task.sh against the scratch repositories of fixture.sh: the task a set of branches names,
# and the branches `cut` makes.

set -eu

. "$(dirname "$0")/fixture.sh"

# task <checkout> <arguments>: runs that checkout's copy. stdout lands in $out, stderr in $err and the exit
# status in $status.
task() {
  checkout=$1
  shift
  status=0
  out=$("$checkout/scripts/task.sh" "$@" 2> "$scratch/stderr") || status=$?
  err=$(cat "$scratch/stderr")
}

assert_line() {
  printf '%s\n' "$out" | grep -Fqx -e "$1" || fail "stdout should have the line '$1', got '$out'"
}

assert_no_line() {
  if printf '%s\n' "$out" | grep -q -e "$1"; then
    fail "stdout should have no line with '$1', got '$out'"
  fi
}

assert_says() {
  case $err in
    *"$1"*) ;;
    *) fail "stderr should say '$1', got '$err'" ;;
  esac
}

on_branch() {
  git -C "$1" switch --quiet -c "$2"
}

upstream_of() {
  git -C "$1" rev-parse --abbrev-ref "$2@{upstream}" 2> /dev/null || echo none
}

remote_main_of() {
  git -C "$1" rev-parse origin/main
}

# The fixture's home has no remote, and a branch of home is cut from one.
home_remote() {
  git init --quiet --bare -b main "$scratch/remotes/home.git"
  git -C "$home" remote add origin "$scratch/remotes/home.git"
  git -C "$home" push --quiet origin main
  git -C "$home" remote set-head origin main
}

# write_spec <lead checkout> <number> [<table row>...]: a spec, with the table when rows are given.
write_spec() {
  spec_dir="$1/.agents/tasks/$2-some-task"
  shift 2
  mkdir -p "$spec_dir"
  {
    printf '# Some task\n\n| | |\n| --- | --- |\n| Feature branch | `issue` |\n\n'
    if [ $# -gt 0 ]; then
      printf '## Task repositories\n\n<!-- a comment -->\n\n| Land order | Repository | Branch |\n| --- | --- | --- |\n'
      printf '%s\n' "$@"
      printf '\n'
    fi
    printf '## Context & goal\n\n| 9 | not | a row |\n'
  } > "$spec_dir/spec.md"
}

# write_ticket <lead checkout> <number> <NN> [<repository>]
write_ticket() {
  ticket_dir="$1/.agents/tasks/$2-some-task/tickets/$3-a-ticket"
  mkdir -p "$ticket_dir"
  {
    printf '# A ticket\n\n| | |\n| --- | --- |\n'
    [ -z "${4:-}" ] || printf '| Repository | %s |\n' "$4"
    printf '| Blocked by | none |\n\n## What to build\n\n| Repository | not-this |\n'
  } > "$ticket_dir/spec.md"
}

setup 'resolve: the lead form names a task of the repository it is in' kid kid-extra
on_branch "$home/kid" issue-12
task "$home" resolve
assert_eq "$status" 0 'exit status'
assert_line 'lead: kid'
assert_line 'issue: 12'
assert_line 'task folder: none'
assert_line 'spec: none'
assert_line 'spanning: no'
assert_line "repository: - kid issue-12 ok remotes/kid $home/kid"
assert_no_line 'kid-extra'

setup 'resolve: the other form names a task of the lead, and without a table the branches give the repositories' kid kid-extra
on_branch "$home/kid-extra" kid-issue-12
task "$home" resolve
assert_eq "$status" 0 'exit status'
assert_line 'lead: kid'
assert_line 'spanning: yes'
assert_line "repository: - kid issue-12 on:local-work remotes/kid $home/kid"
assert_line "repository: - kid-extra kid-issue-12 ok remotes/kid-extra $home/kid-extra"

setup 'resolve: home is a lead under its repository name' kid kid-extra
on_branch "$home/kid" frontend-home-issue-7
task "$home" resolve
assert_eq "$status" 0 'exit status'
assert_line 'lead: frontend-home'
assert_line "repository: - frontend-home issue-7 on:main none $home"
assert_line "repository: - kid frontend-home-issue-7 ok remotes/kid $home/kid"

# no_task <what the branch is> <repository> <branch>
no_task() {
  setup "resolve: $1 names no task" kid kid-extra
  on_branch "$home/$2" "$3"
  task "$home" resolve
  assert_eq "$status" 2 'exit status'
  assert_eq "$out" '' 'stdout'
  assert_says 'no branch names a task'
}
no_task 'a name that only starts as the lead form' kid issue-12-fix
no_task 'a name with no number' kid issue-next
no_task 'a prefix that is no repository' kid other-issue-12
no_task 'a repository that names itself as the lead' kid kid-issue-12
no_task 'a branch of any other name' kid sidebar-fix

setup 'resolve: the table of the spec gives the repositories, in its order' kid kid-extra not-cloned
on_branch "$home/kid" issue-12
write_spec "$home/kid" 12 '| 1 | kid-extra | `kid-issue-12` |' '| 2 | not-cloned | `kid-issue-12` |' '| 3 | kid | `issue-12` |'
task "$home" resolve
assert_eq "$status" 0 'exit status'
assert_line "task folder: $home/kid/.agents/tasks/12-some-task"
assert_line "spec: $home/kid/.agents/tasks/12-some-task/spec.md"
assert_line 'spanning: yes'
assert_eq "$(printf '%s\n' "$out" | grep -c '^repository: ')" 3 'one line per row, and none for a table elsewhere'
assert_eq "$(printf '%s\n' "$out" | grep '^repository: ' | cut -d ' ' -f 2-3 | tr '\n' ',')" \
  '1 kid-extra,2 not-cloned,3 kid,' 'the land order'
assert_line "repository: 1 kid-extra kid-issue-12 on:local-work remotes/kid-extra $home/kid-extra"
assert_line "repository: 2 not-cloned kid-issue-12 absent none $home/not-cloned"
assert_line "repository: 3 kid issue-12 ok remotes/kid $home/kid"

setup 'resolve: a spec without the table is a task in one repository' kid kid-extra
on_branch "$home/kid" issue-12
write_spec "$home/kid" 12
task "$home" resolve
assert_eq "$status" 0 'exit status'
assert_line "spec: $home/kid/.agents/tasks/12-some-task/spec.md"
assert_line 'spanning: no'
assert_line "repository: - kid issue-12 ok remotes/kid $home/kid"

# bad_table <what is wrong> <message> <table row>...
bad_table() {
  setup "resolve: $1 is refused" kid kid-extra
  on_branch "$home/kid" issue-12
  label=$2
  shift 2
  write_spec "$home/kid" 12 "$@"
  task "$home" resolve
  assert_eq "$status" 1 'exit status'
  assert_eq "$out" '' 'stdout'
  assert_says "$label"
}
bad_table 'a row left as the template has it' 'not a row of the Task repositories table' \
  '| 1 | <repository name> | `<lead>-issue-<number>` |' '| 2 | kid | `issue-12` |'
bad_table 'a repository that is no child' 'not a row of the Task repositories table' \
  '| 1 | other | `kid-issue-12` |' '| 2 | kid | `issue-12` |'
bad_table 'a branch of the wrong form' 'the branch of kid-extra is kid-issue-12' \
  '| 1 | kid-extra | `issue-12` |' '| 2 | kid | `issue-12` |'
bad_table 'a table without the lead' 'lacks the lead, kid' '| 1 | kid-extra | `kid-issue-12` |'
bad_table 'a repository listed twice' 'kid is listed twice' '| 1 | kid | `issue-12` |' '| 2 | kid | `issue-12` |'

setup 'resolve: several tasks are refused until one is named' kid kid-extra
on_branch "$home/kid" issue-12
on_branch "$home/kid-extra" issue-30
task "$home" resolve
assert_eq "$status" 1 'exit status'
assert_says 'kid#12'
assert_says 'kid-extra#30'
task "$home" resolve --repository kid-extra
assert_eq "$status" 0 'exit status with --repository'
assert_line 'lead: kid-extra'
assert_line 'issue: 30'
task "$home" resolve --task 'kid#12'
assert_eq "$status" 0 'exit status with --task'
assert_line 'lead: kid'
task "$home" resolve --task 'kid#12' --repository kid
assert_eq "$status" 1 'exit status with both'

setup 'resolve: --task reads no branch' kid kid-extra
task "$home" resolve --task 'kid#12'
assert_eq "$status" 0 'exit status'
assert_line "repository: - kid issue-12 on:local-work remotes/kid $home/kid"
task "$home" resolve --task 'other#12'
assert_eq "$status" 1 'exit status for a lead that is no repository'
task "$home" resolve --task 'kid#next'
assert_eq "$status" 1 'exit status for no number'

setup "resolve: home's own issue branch is a task when no child names one" kid kid-extra
on_branch "$home" issue-12
task "$home" resolve
assert_eq "$status" 0 'exit status'
assert_line 'lead: frontend-home'
assert_line 'issue: 12'

setup "resolve: home's own issue branch is the name of the worktree when a child names a task" kid kid-extra
on_branch "$home" issue-12
on_branch "$home/kid" issue-12
task "$home" resolve
assert_eq "$status" 0 'exit status'
assert_line 'lead: kid'
write_spec "$home" 12
task "$home" resolve
assert_eq "$status" 1 'exit status once home has a task folder of that number'
assert_says 'frontend-home#12'

setup "resolve: a child on home's other branch agrees with home's own" kid kid-extra
on_branch "$home" issue-12
on_branch "$home/kid" frontend-home-issue-12
task "$home" resolve
assert_eq "$status" 0 'exit status'
assert_line 'lead: frontend-home'
assert_line 'spanning: yes'

setup "resolve: a ticket is in the repository its header names, or in the lead" kid kid-extra
on_branch "$home/kid" issue-12
write_spec "$home/kid" 12 '| 1 | kid-extra | `kid-issue-12` |' '| 2 | kid | `issue-12` |'
write_ticket "$home/kid" 12 01 kid-extra
write_ticket "$home/kid" 12 02
write_ticket "$home/kid" 12 03 frontend-home
task "$home" resolve --ticket 01
assert_eq "$status" 0 'exit status'
assert_line "ticket: 01 kid-extra $home/kid-extra"
task "$home" resolve --ticket 02
assert_line "ticket: 02 kid $home/kid"
task "$home" resolve --ticket 03
assert_eq "$status" 1 'exit status for a repository the table lacks'
assert_says 'not a task repository: frontend-home'
task "$home" resolve --ticket 09
assert_eq "$status" 1 'exit status for a ticket that is not there'

setup 'cut: each repository gets its branch from its remote main branch' kid kid-extra
home_remote
task "$home" cut 'frontend-home#7' kid
assert_eq "$status" 0 'exit status'
assert_line "frontend-home issue-7 cut $home"
assert_line "kid frontend-home-issue-7 cut $home/kid"
assert_eq "$(branch_of "$home")" issue-7 "home's branch"
assert_eq "$(branch_of "$home/kid")" frontend-home-issue-7 "the child's branch"
assert_eq "$(head_of "$home/kid")" "$(remote_main_of "$home/kid")" 'the branch starts at remote main'
assert_eq "$(upstream_of "$home/kid" frontend-home-issue-7)" none 'the branch has no upstream'
assert_eq "$(branch_of "$home/kid-extra")" local-work 'a repository that was not given is left alone'

setup 'cut: the table of the spec gives the repositories, and the untracked spec moves along' kid kid-extra
write_spec "$home/kid" 12 '| 1 | kid-extra | `kid-issue-12` |' '| 2 | kid | `issue-12` |'
task "$home" cut 'kid#12'
assert_eq "$status" 0 'exit status'
assert_eq "$(branch_of "$home/kid")" issue-12 "the lead's branch"
assert_eq "$(branch_of "$home/kid-extra")" kid-issue-12 "the other repository's branch"
assert_exists "$home/kid/.agents/tasks/12-some-task/spec.md"

setup 'cut: a repository on its branch is left alone, whatever the branch holds' kid kid-extra
on_branch "$home/kid" issue-12
echo work > "$home/kid/work.txt"
commit "$home/kid" 'Work of the task'
before=$(head_of "$home/kid")
task "$home" cut 'kid#12' kid-extra
assert_eq "$status" 0 'exit status'
assert_line "kid issue-12 already $home/kid"
assert_line "kid-extra kid-issue-12 cut $home/kid-extra"
assert_eq "$(head_of "$home/kid")" "$before" 'the branch is where it was'

setup 'cut: a branch that exists with no commit of its own is switched to' kid kid-extra
git -C "$home/kid" branch --quiet --no-track issue-12 origin/main
git -C "$home/kid-extra" push --quiet origin origin/main:refs/heads/kid-issue-12
task "$home" cut 'kid#12' kid-extra
assert_eq "$status" 0 'exit status'
assert_line "kid issue-12 switched $home/kid"
assert_line "kid-extra kid-issue-12 switched $home/kid-extra"
assert_eq "$(branch_of "$home/kid")" issue-12 'the local branch'
assert_eq "$(branch_of "$home/kid-extra")" kid-issue-12 'the branch only the remote had'
assert_eq "$(upstream_of "$home/kid-extra" kid-issue-12)" origin/kid-issue-12 'it tracks the remote one'

setup 'cut: a branch that holds commits is refused, and nothing is cut' kid kid-extra
git -C "$home/kid-extra" branch kid-issue-12 local-work
task "$home" cut 'kid#12' kid-extra
assert_eq "$status" 1 'exit status'
assert_eq "$out" '' 'stdout'
assert_says 'kid-extra: the branch kid-issue-12 holds commits that origin/main lacks'
assert_says 'Ahead of main'
assert_says 'nothing was cut'
assert_eq "$(branch_of "$home/kid")" local-work 'the lead is left as it was'
assert_eq "$(git -C "$home/kid" branch --list issue-12)" '' 'no branch is made in the lead'

setup 'cut: a branch only the remote has is refused too when it holds commits' kid kid-extra
git -C "$home/kid" push --quiet origin local-work:refs/heads/issue-12
task "$home" cut 'kid#12'
assert_eq "$status" 1 'exit status'
assert_says 'kid: the branch origin/issue-12 holds commits that origin/main lacks'

setup 'cut: a child the task worktree lacks is added on its branch' kid kid-extra
"$home/scripts/task-worktree.sh" create some-work kid@origin/main > /dev/null 2>&1
task "$wts/some-work" cut 'kid#12' kid-extra
assert_eq "$status" 0 'exit status'
assert_line "kid issue-12 cut $wts/some-work/kid"
assert_line "kid-extra kid-issue-12 added $wts/some-work/kid-extra"
assert_eq "$(branch_of "$wts/some-work/kid")" issue-12 "the lead's branch, in the worktree"
assert_eq "$(branch_of "$wts/some-work/kid-extra")" kid-issue-12 'the added child is on its branch'
assert_eq "$(head_of "$wts/some-work/kid-extra")" "$(remote_main_of "$home/kid-extra")" 'the branch starts at remote main'
assert_eq "$(branch_of "$home/kid")" local-work 'the main clone is left alone'
task "$wts/some-work" resolve
assert_eq "$status" 0 'exit status of resolve in the worktree'
assert_line "repository: - kid-extra kid-issue-12 ok remotes/kid-extra $wts/some-work/kid-extra"

setup 'cut: a branch checked out in another worktree is refused' kid kid-extra
"$home/scripts/task-worktree.sh" create some-work kid:issue-12 > /dev/null 2>&1
task "$home" cut 'kid#12'
assert_eq "$status" 1 'exit status'
assert_says 'kid: the branch issue-12 is checked out in another worktree'

setup 'cut: a repository that is no child is refused' kid kid-extra
task "$home" cut 'kid#12' other
assert_eq "$status" 1 'exit status'
assert_eq "$(git -C "$home/kid" branch --list issue-12)" '' 'no branch is made'

finish task
