#!/bin/sh

# Prints the children of children.txt as `<name> <url>` lines, one per child, and fails on a malformed list.
# The one parser of the list: every script that needs the children reads them through this one.
#
#   scripts/children.sh                         every child
#   scripts/children.sh --category <category>   the children of one category: product or tooling
#   scripts/children.sh --active                the children that are not frozen
#   scripts/children.sh --frozen                the frozen children
#
# A category and a status combine. The whole list is checked whatever is asked for.

set -eu

usage() {
  echo "usage: $0 [--category product|tooling] [--active|--frozen]" >&2
  exit 2
}

category=''
status=''
while [ $# -gt 0 ]; do
  case "$1" in
    --category)
      [ $# -ge 2 ] && [ -z "$category" ] || usage
      category=$2
      shift 2
      ;;
    --active|--frozen)
      [ -z "$status" ] || usage
      status=${1#--}
      shift
      ;;
    *) usage ;;
  esac
done
case "$category" in
  ''|product|tooling) ;;
  *) usage ;;
esac

root=$(cd "$(dirname "$0")/.." && pwd)

awk -v category="$category" -v status="$status" '
  /^[[:space:]]*(#|$)/ { next }
  NF < 3 || NF > 4 { printf "children.txt:%d: expected `<name> <url> <category> [frozen]`, got: %s\n", NR, $0 > "/dev/stderr"; bad = 1; next }
  $1 == "home" { printf "children.txt:%d: `home` is reserved for the home repo itself\n", NR > "/dev/stderr"; bad = 1; next }
  $1 !~ /^[a-z0-9][a-z0-9._-]*$/ { printf "children.txt:%d: not a directory name: %s\n", NR, $1 > "/dev/stderr"; bad = 1; next }
  $3 != "product" && $3 != "tooling" { printf "children.txt:%d: not a category, which is `product` or `tooling`: %s\n", NR, $3 > "/dev/stderr"; bad = 1; next }
  NF == 4 && $4 != "frozen" { printf "children.txt:%d: the fourth field is `frozen` or nothing, got: %s\n", NR, $4 > "/dev/stderr"; bad = 1; next }
  seen[$1]++ { printf "children.txt:%d: listed twice: %s\n", NR, $1 > "/dev/stderr"; bad = 1; next }
  category != "" && $3 != category { next }
  status == "frozen" && NF != 4 { next }
  status == "active" && NF == 4 { next }
  { print $1, $2 }
  END { exit bad }
' "$root/children.txt"
