#!/bin/sh

# Runs scripts/children.sh against a children list written by each case: what it prints for each filter,
# and every line it refuses.

set -eu

. "$(dirname "$0")/fixture.sh"

home="$scratch/home"
mkdir -p "$home/scripts"
cp "$repo/scripts/children.sh" "$home/scripts/"

# list <case name> <children.txt lines>
list() {
  current=$1
  shift
  printf '%s\n' "$@" > "$home/children.txt"
}

# children <arguments>: stdout lands in $out, stderr in $err and the exit status in $status.
children() {
  status=0
  out=$("$home/scripts/children.sh" "$@" 2> "$scratch/stderr") || status=$?
  err=$(cat "$scratch/stderr")
}

assert_says() {
  case $err in
    *"$1"*) ;;
    *) fail "stderr should say '$1', got '$err'" ;;
  esac
}

# refuses <case name> <line> <message>: a list with that one line fails and names the line.
refuses() {
  list "$1" "$2"
  children
  assert_eq "$status" 1 'exit status'
  assert_eq "$out" '' 'the refused line is not printed'
  assert_says "children.txt:1: $3"
}

app='app git@example.com:org/app.git'
sdk='sdk git@example.com:org/sdk.git'
bot='bot git@example.com:org/bot.git'
old='old git@example.com:org/old.git'
all="$app
$sdk
$bot
$old"

whole() {
  list "$1" '# A comment' '' "$app product" "$sdk product frozen" "$bot tooling" "$old tooling frozen"
}

whole 'no argument: every child as `<name> <url>`, without its category and status'
children
assert_eq "$status" 0 'exit status'
assert_eq "$out" "$all" 'stdout'
assert_eq "$err" '' 'stderr'

whole '--category: the children of that category, frozen or not'
children --category product
assert_eq "$out" "$app
$sdk" 'product'
children --category tooling
assert_eq "$out" "$bot
$old" 'tooling'

whole '--active and --frozen: the two halves of the list'
children --active
assert_eq "$out" "$app
$bot" 'active'
children --frozen
assert_eq "$out" "$sdk
$old" 'frozen'

whole 'a category and a status combine, in either order'
children --category product --active
assert_eq "$out" "$app" 'the active product children'
children --frozen --category tooling
assert_eq "$out" "$old" 'the frozen tooling children'

list 'a filter that matches no child prints nothing and passes' "$app product"
children --category tooling
assert_eq "$status" 0 'exit status'
assert_eq "$out" '' 'stdout'

refuses 'a line without a category is refused' "$app" 'expected `<name> <url> <category> [frozen]`'
refuses 'a line with a fifth field is refused' "$app product frozen more" 'expected `<name> <url> <category> [frozen]`'
refuses 'an unknown category is refused' "$app library" 'not a category, which is `product` or `tooling`: library'
refuses 'a fourth field other than `frozen` is refused' "$app product archived" 'the fourth field is `frozen` or nothing, got: archived'
refuses 'the name `home` is refused' 'home git@example.com:org/home.git tooling' '`home` is reserved'
refuses 'a name that is no directory name is refused' 'App git@example.com:org/app.git product' 'not a directory name: App'

list 'a child listed twice is refused' "$app product" "$app tooling"
children
assert_eq "$status" 1 'exit status'
assert_says 'children.txt:2: listed twice: app'

list 'a refused line fails the run whatever the filter leaves out' "$app product" "$bot"
children --category product
assert_eq "$status" 1 'exit status'
assert_eq "$out" "$app" 'the valid lines are still printed'

for arguments in '--category' '--category library' '--active --frozen' '--category product --category tooling' '--names'; do
  whole "usage: \`$arguments\` is refused before the list is read"
  # shellcheck disable=SC2086
  children $arguments
  assert_eq "$status" 2 'exit status'
  assert_eq "$out" '' 'stdout'
  assert_says 'usage:'
done

finish 'children.sh'
