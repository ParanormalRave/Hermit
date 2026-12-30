#!/usr/bin/env bash
# tests/test_real_apt.sh — the package part against the REAL apt.
# It really installs the tiny "hello" package, so it only runs when you ask for
# it, and only belongs on a throwaway machine (CI, a container, a test VM):
#   HERMIT_REAL_APT=yes bash tests/test_real_apt.sh
set -uo pipefail

if [ "${HERMIT_REAL_APT:-}" != yes ]; then
  echo "skipped: set HERMIT_REAL_APT=yes on a throwaway machine to run this"
  exit 0
fi

REPO=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
WORK=$(mktemp -d)
cleanup() {
  case "$WORK" in
    *..*) ;;
    /tmp/?*) rm -r -- "$WORK" ;;
  esac
}
trap cleanup EXIT

fails=0
check() {
  local name=$1
  shift
  if "$@"; then printf 'PASS %s\n' "$name"; else printf 'FAIL %s\n' "$name"; fails=$((fails + 1)); fi
}

mkdir -p "$WORK/old/Documents" "$WORK/new" "$WORK/drive"
echo hi >"$WORK/old/Documents/a.txt"
list="$WORK/drive/hermit-backup/packages.tsv"

HOME="$WORK/old" "$REPO/hermit" backup "$WORK/drive"
check "backup exits 0" test "$?" -eq 0
check "the real package list is not empty" test -s "$list"

HOME="$WORK/new" "$REPO/hermit" restore "$WORK/drive" --dry-run >"$WORK/plan"
check "dry run on the real list exits 0" test "$?" -eq 0
check "everything on this machine is already here" grep -q 'would install 0 package(s)' "$WORK/plan"

printf 'apt\thello\napt\tno-such-package-hermit\n' >"$list"
printf 'y\n' | HOME="$WORK/new" "$REPO/hermit" restore "$WORK/drive" --install-packages
check "one real and one unknown package exits 6" test "$?" -eq 6
check "hello was really installed" test -x /usr/bin/hello

printf '\n%d failure(s)\n' "$fails"
[ "$fails" -eq 0 ]
