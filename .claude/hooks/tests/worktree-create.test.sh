#!/bin/sh

# Runs worktree-create.sh against the scratch repositories of fixture.sh.

set -eu

. "$(dirname "$0")/fixture.sh"

# run <name> <cwd>: the hook's stdout lands in $out and its exit status in $status.
run() {
  status=0
  out=$(printf '{"hook_event_name":"WorktreeCreate","name":"%s","cwd":"%s"}' "$1" "$2" |
    "$home/.claude/hooks/worktree-create.sh" 2>"$scratch/stderr") || status=$?
}

remote_main_of() {
  git -C "$home/$1" rev-parse origin/main
}

branches_of() {
  git -C "$1" branch --list | wc -l | tr -d ' '
}

# land <child>: a commit on the child's remote main that its clone in home has not fetched. It is the
# HEAD of $scratch/elsewhere.
land() {
  rm -rf "$scratch/elsewhere"
  git clone --quiet "$scratch/remotes/$1.git" "$scratch/elsewhere"
  echo landed > "$scratch/elsewhere/landed.txt"
  commit "$scratch/elsewhere" 'Landed since the last fetch'
  git -C "$scratch/elsewhere" push --quiet origin main
}

# A name that starts with a child's name, cloned or not, is a name like any other.
for called in scratchpad issue-12 kid-task kid-extra-task not-cloned-task; do
  setup "from the main clone, a worktree named $called holds every cloned child, detached at its remote main" kid kid-extra not-cloned
  run "$called" "$home"
  assert_eq "$status" 0 'exit status'
  assert_eq "$out" "$wts/$called" 'stdout is the worktree path and nothing else'
  assert_eq "$(branch_of "$wts/$called")" "$called" 'home branch'
  assert_eq "$(head_of "$wts/$called")" "$(head_of "$home")" 'home worktree starts at the session HEAD'
  for child in kid kid-extra; do
    assert_eq "$(branch_of "$wts/$called/$child")" '' "$child is detached"
    assert_eq "$(head_of "$wts/$called/$child")" "$(remote_main_of "$child")" "$child is at its remote main"
    assert_eq "$(branches_of "$home/$child")" 2 "no branch is made in $child"
  done
  assert_absent "$wts/$called/not-cloned"
done

setup 'from the main clone, each child is fetched first, and a fetch that fails is no error' kid kid-extra
land kid
last_seen=$(remote_main_of kid-extra)
git -C "$home/kid-extra" remote set-url origin "$scratch/remotes/gone.git"
run task "$home"
assert_eq "$status" 0 'exit status'
assert_eq "$(head_of "$wts/task/kid")" "$(head_of "$scratch/elsewhere")" 'kid is at the commit its remote main has now'
assert_eq "$(head_of "$wts/task/kid-extra")" "$last_seen" 'a child whose fetch fails is at the remote main it last saw'

setup 'inside a task worktree, each child is at the commit its copy there is on' kid kid-extra
run task "$home"
echo home-work > "$wts/task/home-work.txt"
commit "$wts/task" 'Home work in the task worktree'
git -C "$wts/task/kid" switch --quiet -c issue-12
echo child-work > "$wts/task/kid/child-work.txt"
commit "$wts/task/kid" 'Child work on a branch'
echo child-work > "$wts/task/kid-extra/child-work.txt"
commit "$wts/task/kid-extra" 'Child work on no branch'
run agent-1 "$wts/task"
assert_eq "$status" 0 'exit status'
assert_eq "$out" "$wts/agent-1" 'the worktree sits beside the one it was made in, not inside it'
assert_eq "$(branch_of "$wts/agent-1")" agent-1 'home branch'
assert_eq "$(head_of "$wts/agent-1")" "$(head_of "$wts/task")" 'home starts at the task worktree HEAD'
for child in kid kid-extra; do
  assert_eq "$(branch_of "$wts/agent-1/$child")" '' "$child is detached"
  assert_eq "$(head_of "$wts/agent-1/$child")" "$(head_of "$wts/task/$child")" "$child is at the commit of the task worktree copy"
done
assert_eq "$(branch_of "$wts/task/kid")" issue-12 'the branch stays in the worktree it was cut in'
run agent-2 "$wts/task/kid"
assert_eq "$status" 0 'exit status with the session directory inside the child'
for child in kid kid-extra; do
  assert_eq "$(head_of "$wts/agent-2/$child")" "$(head_of "$wts/task/$child")" "$child, from inside the child"
done

setup 'a child that the session checkout lacks is not in the worktree' kid kid-extra
"$home/scripts/task-worktree.sh" create narrow kid:issue-12 > /dev/null 2>&1
run agent-1 "$wts/narrow"
assert_eq "$status" 0 'exit status'
assert_eq "$(branch_of "$wts/agent-1/kid")" '' 'the child that is there is detached'
assert_eq "$(head_of "$wts/agent-1/kid")" "$(head_of "$wts/narrow/kid")" 'the child that is there'
assert_absent "$wts/agent-1/kid-extra"

setup 'an existing worktree is reopened as it is, with its branches untouched' kid kid-extra
run task "$home"
git -C "$wts/task" switch --quiet -c issue-7
git -C "$wts/task/kid" switch --quiet -c issue-12
echo work > "$wts/task/kid/work.txt"
commit "$wts/task/kid" 'Work'
echo dirty > "$wts/task/kid/dirty.txt"
before=$(head_of "$wts/task/kid")
untouched=$(head_of "$wts/task/kid-extra")
land kid-extra
run task "$home"
assert_eq "$status" 0 'exit status'
assert_eq "$out" "$wts/task" 'stdout'
assert_eq "$(branch_of "$wts/task")" issue-7 'home branch is untouched'
assert_eq "$(branch_of "$wts/task/kid")" issue-12 'child branch is untouched'
assert_eq "$(head_of "$wts/task/kid")" "$before" 'child HEAD is untouched'
assert_exists "$wts/task/kid/dirty.txt"
assert_eq "$(head_of "$wts/task/kid-extra")" "$untouched" 'a detached child does not move with its remote main'
run agent-1 "$wts/task"
run agent-1 "$wts/task"
assert_eq "$status" 0 'exit status, a worktree made in a task worktree'
assert_eq "$(head_of "$wts/agent-1/kid")" "$before" 'its child is untouched'

setup 'a reopened worktree that lost a child gets it back detached, and its branch stays in the child repository' kid kid-extra
run task "$home"
git -C "$wts/task/kid" switch --quiet -c issue-12
echo work > "$wts/task/kid/work.txt"
commit "$wts/task/kid" 'Work'
before=$(head_of "$wts/task/kid")
git -C "$home/kid" worktree remove "$wts/task/kid"
run task "$home"
assert_eq "$status" 0 'exit status'
assert_eq "$(branch_of "$wts/task/kid")" '' 'the child is detached'
assert_eq "$(head_of "$wts/task/kid")" "$(remote_main_of kid)" 'the child is at its remote main'
assert_eq "$(git -C "$home/kid" rev-parse issue-12)" "$before" 'the branch is where it was'

setup 'worktree-include files are copied when listed and gitignored' kid kid-extra
mkdir -p "$home/kid/.cache/deep"
echo env > "$home/kid/.env.local"
echo cached > "$home/kid/.cache/deep/file"
echo secret > "$home/kid/secret.txt"
echo loose > "$home/kid/loose.txt"
run task "$home"
assert_eq "$(cat "$wts/task/kid/.env.local" 2>/dev/null)" env 'listed and ignored file'
assert_eq "$(cat "$wts/task/kid/.cache/deep/file" 2>/dev/null)" cached 'file in a listed and ignored directory'
assert_absent "$wts/task/kid/secret.txt"
assert_absent "$wts/task/kid/loose.txt"
assert_eq "$(git -C "$wts/task/kid" status --porcelain)" '' 'the child worktree is clean'
echo changed > "$wts/task/kid/.env.local"
run agent-1 "$wts/task"
assert_eq "$(cat "$wts/agent-1/kid/.env.local" 2>/dev/null)" changed 'a worktree made in a task worktree copies from that one'

setup 'inherited git variables do not redirect the hook' kid kid-extra
export GIT_DIR="$home/kid/.git" GIT_WORK_TREE="$home/kid" GIT_INDEX_FILE="$home/kid/.git/index"
run task "$home"
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE
assert_eq "$status" 0 'exit status'
assert_eq "$(branch_of "$wts/task")" task 'home branch'
assert_eq "$(head_of "$wts/task/kid-extra")" "$(remote_main_of kid-extra)" 'the other child'
assert_eq "$(git -C "$home/kid" status --porcelain)" '' 'the child clone is untouched'

setup 'a refusal leaves nothing behind' kid kid-extra
run 'a/b' "$home"
assert_eq "$status" 1 'exit status for a name with a slash'
assert_eq "$out" '' 'no path on stdout'
git -C "$home/kid-extra" remote remove origin
run task "$home"
assert_eq "$status" 1 'exit status for a child with no remote main'
assert_eq "$out" '' 'no path on stdout'
assert_absent "$wts/task"
assert_eq "$(git -C "$home" branch --list task)" '' 'no home branch'
assert_eq "$(git -C "$home/kid" worktree list --porcelain | grep -c '^worktree ')" 1 'no worktree of the other child'

finish worktree-create
