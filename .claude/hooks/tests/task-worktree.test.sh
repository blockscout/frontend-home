#!/bin/sh

# Runs scripts/task-worktree.sh against the scratch repositories of fixture.sh. The hook tests cover what
# the hooks ask of it: every child detached, a worktree made in another with --from, the .worktreeinclude
# copies and the removal of a proven worktree.

set -eu

. "$(dirname "$0")/fixture.sh"

# tw <arguments>: stdout lands in $out, stderr in $err and the exit status in $status.
tw() {
  status=0
  out=$("$home/scripts/task-worktree.sh" "$@" 2> "$scratch/stderr") || status=$?
  err=$(cat "$scratch/stderr")
}

assert_says() {
  case $err in
    *"$1"*) ;;
    *) fail "stderr should say '$1', got '$err'" ;;
  esac
}

lock_of() {
  cat "$(git -C "$1" rev-parse --absolute-git-dir)/locked" 2> /dev/null || echo none
}

upstream_of() {
  git -C "$1" rev-parse --abbrev-ref "$2@{upstream}" 2> /dev/null || echo none
}

remote_main_of() {
  git -C "$home/$1" rev-parse origin/main
}

worktrees_of() {
  git -C "$1" worktree list --porcelain | grep -c '^worktree ' || true
}

setup 'create: the worktree holds exactly the children given, each as its spec says' kid kid-extra not-cloned
tw create duo kid@origin/main kid-extra:feature
assert_eq "$status" 0 'exit status'
assert_eq "$out" "$wts/duo" 'stdout is the worktree path and nothing else'
assert_eq "$(branch_of "$wts/duo")" duo 'home branch'
assert_eq "$(head_of "$wts/duo")" "$(head_of "$home")" 'home worktree starts at the main clone HEAD'
assert_eq "$(branch_of "$wts/duo/kid")" '' 'a child given a ref is detached'
assert_eq "$(head_of "$wts/duo/kid")" "$(remote_main_of kid)" 'the detached child is at the ref'
assert_eq "$(branch_of "$wts/duo/kid-extra")" feature 'a child given a branch is on it'
assert_eq "$(head_of "$wts/duo/kid-extra")" "$(remote_main_of kid-extra)" 'a new branch starts at remote main'
assert_eq "$(upstream_of "$home/kid-extra" feature)" none 'a new branch has no upstream'
assert_absent "$wts/duo/not-cloned"
assert_eq "$(lock_of "$wts/duo")" none 'no lock unless asked for'

setup 'create: no child given makes the home worktree alone' kid kid-extra
tw create alone
assert_eq "$status" 0 'exit status'
assert_eq "$(branch_of "$wts/alone")" alone 'home branch'
assert_absent "$wts/alone/kid"
assert_absent "$wts/alone/kid-extra"

setup 'create: a branch with a base is cut from it, whatever the remote has' kid kid-extra
git -C "$home/kid" push --quiet origin local-work:topic
tw create based kid:topic:origin/main kid-extra:other:HEAD
assert_eq "$status" 0 'exit status'
assert_eq "$(head_of "$wts/based/kid")" "$(remote_main_of kid)" 'the branch starts at its base, not at the remote branch'
assert_eq "$(upstream_of "$home/kid" topic)" none 'the branch has no upstream'
assert_eq "$(head_of "$wts/based/kid-extra")" "$(head_of "$home/kid-extra")" 'HEAD is the HEAD of the child clone'

setup 'create: --home-base is the commit the home branch is cut from' kid kid-extra
first=$(head_of "$home")
echo more > "$home/more.txt"
commit "$home" 'More'
tw create pinned --home-base "$first" kid@origin/main
assert_eq "$status" 0 'exit status'
assert_eq "$(head_of "$wts/pinned")" "$first" 'home worktree starts at the base'

setup 'create: --fetch reads the remote as it is now, and a fetch that fails is no error' kid kid-extra
rm -rf "$scratch/elsewhere"
git clone --quiet "$scratch/remotes/kid.git" "$scratch/elsewhere"
echo landed > "$scratch/elsewhere/landed.txt"
commit "$scratch/elsewhere" 'Landed since the last fetch'
git -C "$scratch/elsewhere" push --quiet origin main
before=$(remote_main_of kid)
tw create stale kid@origin/main
assert_eq "$(head_of "$wts/stale/kid")" "$before" 'without --fetch the ref is read as it is'
tw create current --fetch --home-base HEAD kid@origin/main
assert_eq "$status" 0 'exit status, with a home that has no remote to fetch'
assert_eq "$(head_of "$wts/current/kid")" "$(head_of "$scratch/elsewhere")" 'with --fetch the ref is the remote one'

setup 'create: --lock locks the home worktree and every child in it' kid kid-extra
tw create held --lock 'run 42' kid@origin/main kid-extra:feature
assert_eq "$status" 0 'exit status'
for part in "$wts/held" "$wts/held/kid" "$wts/held/kid-extra"; do
  assert_eq "$(lock_of "$part")" 'run 42' "lock reason of $part"
done
tw create held --lock 'another run' kid@origin/main kid-extra:feature
assert_eq "$status" 0 'exit status when everything is already locked'
assert_eq "$(lock_of "$wts/held/kid")" 'run 42' 'a part that is locked keeps its reason'

setup 'create: an existing worktree is reopened, and only the missing parts are made' kid kid-extra
tw create duo kid@origin/main
echo dirty > "$wts/duo/kid/dirty.txt"
tw create duo --lock 'run 42' kid:another kid-extra:feature
assert_eq "$status" 0 'exit status'
assert_eq "$out" "$wts/duo" 'stdout'
assert_eq "$(branch_of "$wts/duo/kid")" '' 'the child that was there is left as it was'
assert_exists "$wts/duo/kid/dirty.txt"
assert_eq "$(git -C "$home/kid" branch --list another)" '' 'no branch is made for it'
assert_eq "$(branch_of "$wts/duo/kid-extra")" feature 'the missing child is added'
assert_eq "$(lock_of "$wts/duo/kid")" 'run 42' 'a part made earlier is locked too'

# refused <what is wrong> <arguments of create>
refused() {
  label=$1
  shift
  tw create "$@"
  assert_eq "$status" 1 "exit status for $label"
  assert_eq "$out" '' "no path on stdout for $label"
  assert_eq "$(ls "$wts" 2> /dev/null)" '' "no worktree for $label"
  assert_eq "$(git -C "$home" branch --list | wc -l | tr -d ' ')" 1 "no home branch for $label"
}

setup 'create: a refusal leaves nothing behind' kid kid-extra not-cloned
refused 'no name'
refused 'a name with a slash' a/b kid@origin/main
refused 'a child that is not listed' task stranger@origin/main
refused 'a child that is not cloned' task not-cloned@origin/main
refused 'a child given twice' task kid@origin/main kid:feature
refused 'a spec with no ref or branch' task kid
refused 'a spec with an empty branch' task kid:
refused 'a branch named HEAD' task kid:HEAD
refused 'a branch with a leading dash' task kid:-dash
refused 'a name HEAD' HEAD kid@origin/main
refused 'a ref the child does not have' task kid@nowhere
refused 'a base the child does not have' task kid:feature:nowhere
refused 'a branch that is checked out' task kid:local-work
refused 'a second child that is refused' task kid:feature kid-extra:local-work
refused 'a home base that home does not have' task --home-base nowhere kid@origin/main
refused 'an unknown option' task --nope kid@origin/main
refused 'an option with no value' task kid@origin/main --lock
refused 'a --from that is not a checkout of this home' task --from "$home/kid" kid@origin/main
assert_eq "$(git -C "$home/kid" branch --list feature)" '' 'no branch in a child'

setup 'create: a name that starts with the name of a child picks no child and no branch' kid kid-extra
tw create kid-task kid-extra@origin/main
assert_eq "$status" 0 'exit status with another child given'
assert_absent "$wts/kid-task/kid"
assert_eq "$(branch_of "$wts/kid-task/kid-extra")" '' 'the child given is as its spec says'
tw create kid-extra-task kid@origin/main
assert_eq "$status" 0 'exit status with the shorter child given'
assert_absent "$wts/kid-extra-task/kid-extra"
tw create kid-alone
assert_eq "$status" 0 'exit status with no child given'
assert_absent "$wts/kid-alone/kid"
for child in kid kid-extra; do
  assert_eq "$(git -C "$home/$child" branch --list task alone)" '' "no branch in $child"
done

setup 'create: a branch the child already has is checked out, local or remote, not cut again' kid kid-extra
git -C "$home/kid" branch existing local-work
git -C "$home/kid" push --quiet origin local-work:pushed
tw create local kid:existing
assert_eq "$(head_of "$wts/local/kid")" "$(head_of "$home/kid")" 'local branch tip'
tw create remote kid:pushed
assert_eq "$(head_of "$wts/remote/kid")" "$(git -C "$home/kid" rev-parse origin/pushed)" 'remote branch tip'
assert_eq "$(upstream_of "$home/kid" pushed)" origin/pushed 'remote branch is tracked'

setup 'create: a branch the child or its remote has needs no remote main' kid kid-extra
git -C "$home/kid" branch --quiet solo main
git -C "$home/kid" push --quiet origin main:shared
git -C "$home/kid" remote set-head origin --delete
git -C "$home/kid" update-ref -d refs/remotes/origin/main
tw create solo kid:solo
assert_eq "$status" 0 'exit status for a local branch'
assert_eq "$(branch_of "$wts/solo/kid")" solo 'the child is on the local branch'
tw create shared kid:shared
assert_eq "$status" 0 'exit status for a remote branch'
assert_eq "$(branch_of "$wts/shared/kid")" shared 'the child is on the remote branch'
tw create fresh kid:fresh
assert_eq "$status" 1 'exit status for a new branch'
assert_says "kid has no remote main branch"
assert_absent "$wts/fresh"

setup 'create: a failure after the first worktree leaves what was made, and discard removes it' kid kid-extra
tw create half kid-extra@origin/main
# The home worktree goes with the child directory in it, and the child still has that path registered.
git -C "$home" worktree remove --force "$wts/half"
tw create half kid@origin/main kid-extra@origin/main
[ "$status" -ne 0 ] || fail 'the exit status should say that git failed'
assert_eq "$out" '' 'no path on stdout'
assert_exists "$wts/half/kid/.git"
assert_absent "$wts/half/kid-extra"
tw discard half
assert_eq "$status" 0 'exit status of discard'
assert_absent "$wts/half"
tw create half kid@origin/main kid-extra@origin/main
assert_eq "$status" 0 'exit status of the next create'
assert_exists "$wts/half/kid-extra/.git"

setup 'discard: locks, uncommitted changes and unlanded commits go with the worktree' kid kid-extra
tw create spent --lock 'run 42' kid:feature kid-extra@origin/main
echo work > "$wts/spent/kid/work.txt"
commit "$wts/spent/kid" 'Work that never landed'
echo dirty > "$wts/spent/kid/dirty.txt"
echo dirty > "$wts/spent/dirty.txt"
echo work > "$wts/spent/kid-extra/work.txt"
commit "$wts/spent/kid-extra" 'Work on no branch'
branch_tip=$(head_of "$wts/spent/kid")
detached_tip=$(head_of "$wts/spent/kid-extra")
tw discard spent
assert_eq "$status" 0 'exit status'
assert_eq "$out" "$(printf 'kid branch feature\nhome branch spent')" 'stdout lists the branches that went'
assert_says "kid branch feature was at $branch_tip"
assert_says "kid-extra was detached at $detached_tip"
assert_absent "$wts/spent"
for clone in "$home" "$home/kid" "$home/kid-extra"; do
  assert_eq "$(worktrees_of "$clone")" 1 "worktrees left in $clone"
done
assert_eq "$(git -C "$home" branch --list spent)" '' 'home branch'
assert_eq "$(git -C "$home/kid" branch --list feature)" '' 'child branch'
assert_eq "$(branch_of "$home/kid")" local-work 'the child clone is untouched'
tw discard spent
assert_eq "$status" 0 'exit status when the worktree is already gone'
assert_eq "$out" '' 'nothing went'

setup 'discard: the main branch of a repository stays' kid kid-extra
tw create mainline kid:main
tw discard mainline
assert_eq "$status" 0 'exit status'
assert_eq "$out" 'home branch mainline' 'stdout'
assert_absent "$wts/mainline"
assert_eq "$(git -C "$home/kid" branch --list main | tr -d ' ')" main 'kid branch main'

setup 'discard: the home branch named after the worktree goes with a home worktree that left it' kid kid-extra
tw create moved
git -C "$wts/moved" switch --quiet -c issue-9
tw discard moved
assert_eq "$status" 0 'exit status'
assert_eq "$out" "$(printf 'home branch issue-9\nhome branch moved')" 'stdout lists both home branches'
assert_says "home branch moved was at $(head_of "$home")"
assert_eq "$(git -C "$home" branch --list issue-9 moved)" '' 'home branches'

setup 'discard: a home branch named after the worktree stays when no other branch holds its commit' kid kid-extra
tw create left
echo work > "$wts/left/work.txt"
commit "$wts/left" 'Work on the branch named after the worktree'
own=$(head_of "$wts/left")
# The only other branch with that commit is the one the worktree is on, and it goes first.
git -C "$wts/left" switch --quiet -c issue-9
tw discard left
assert_eq "$status" 0 'exit status'
assert_eq "$out" 'home branch issue-9' 'stdout'
assert_eq "$(git -C "$home" rev-parse --verify -q refs/heads/left)" "$own" 'home branch left'
git -C "$home" push --quiet . left:refs/remotes/origin/left
tw create left
git -C "$wts/left" switch --quiet -c issue-10 main
tw discard left
assert_eq "$(git -C "$home" rev-parse --verify -q refs/heads/left)" "$own" 'its own remote copy does not vouch for it'

setup 'discard: the home branch named after a detached home worktree stays' kid kid-extra
tw create adrift
git -C "$wts/adrift" switch --quiet --detach
tw discard adrift
assert_eq "$status" 0 'exit status'
assert_eq "$out" '' 'no branch went'
assert_eq "$(git -C "$home" branch --list adrift | tr -d ' ')" adrift 'home branch adrift'

setup 'discard: run from inside the worktree, by the copy inside it' kid kid-extra
tw create within kid@origin/main
status=0
(cd "$wts/within/kid" && "$wts/within/scripts/task-worktree.sh" discard within > /dev/null 2>&1) || status=$?
assert_eq "$status" 0 'exit status'
assert_absent "$wts/within"
assert_eq "$(worktrees_of "$home/kid")" 1 'worktrees left in the child'

setup 'discard: a child git refuses to remove keeps the home worktree, and the other children go' kid kid-extra
tw create stuck kid@origin/main kid-extra:feature
rm -rf "$(git -C "$wts/stuck/kid" rev-parse --absolute-git-dir)"
tw discard stuck
assert_eq "$status" 1 'exit status'
assert_says 'git refused to remove the child worktree of kid'
assert_eq "$(branch_of "$wts/stuck")" stuck 'the home worktree is still there'
assert_absent "$wts/stuck/kid-extra"
assert_eq "$(git -C "$home/kid-extra" branch --list feature)" '' 'the branch of the other child'

setup 'discard: only a task worktree of this home' kid kid-extra
tw create kept kid@origin/main
mkdir "$wts/plain"
for name in plain ../.. . ''; do
  tw discard "$name"
  assert_eq "$status" 1 "exit status for '$name'"
done
tw discard
assert_eq "$status" 1 'exit status for no name'
tw discard kept more
assert_eq "$status" 1 'exit status for two names'
tw nonsense kept
assert_eq "$status" 1 'exit status for an unknown command'
assert_eq "$(branch_of "$wts/kept")" kept 'the task worktree is still there'
assert_exists "$wts/kept/kid/.git"
assert_exists "$wts/plain"
assert_eq "$(branch_of "$home/kid")" local-work 'the child clone is untouched'

setup 'inherited git variables do not redirect the script' kid kid-extra
export GIT_DIR="$home/kid/.git" GIT_WORK_TREE="$home/kid" GIT_INDEX_FILE="$home/kid/.git/index"
tw create led kid-extra:feature
created=$status
tw discard led
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE
assert_eq "$created" 0 'exit status of create'
assert_eq "$status" 0 'exit status of discard'
assert_absent "$wts/led"
assert_eq "$(git -C "$home/kid" status --porcelain)" '' 'the other child clone is untouched'

finish task-worktree
