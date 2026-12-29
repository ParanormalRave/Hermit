#!/usr/bin/env bash
# tests/test_v01.sh — end-to-end: back up a fake home, restore it, check the result.
# Never touches your real home or drives: everything lives in one temp folder.
set -uo pipefail

REPO=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
HERMIT="$REPO/hermit"
WORK=$(mktemp -d)

safe_to_remove() {
  case "$1" in
    *..*)    return 1 ;;
    /tmp/?*) return 0 ;;
    *)       return 1 ;;
  esac
}

cleanup() {
  chmod -R u+w "$WORK" 2>/dev/null
  if safe_to_remove "$WORK"; then
    rm -r -- "$WORK"
  else
    printf 'refusing to remove %s\n' "$WORK" >&2
  fi
}
trap cleanup EXIT

fails=0
pass() { printf 'PASS %s\n' "$1"; }
fail() { printf 'FAIL %s\n' "$1"; fails=$((fails + 1)); }

# check NAME COMMAND...   passes when the command succeeds
check() {
  local name=$1
  shift
  if "$@" >/dev/null 2>&1; then pass "$name"; else fail "$name"; fi
}

# run HOME ANSWER ARGS...   runs hermit with a fake HOME; sets OUT and RC
run() {
  local home=$1 answer=$2
  shift 2
  OUT=$(printf '%s' "$answer" | env HOME="$home" "$HERMIT" "$@" 2>&1)
  RC=$?
}

# check_rc NAME ACTUAL WANTED   passes when the exit code is the one we wanted
check_rc() {
  if [ "$2" -eq "$3" ]; then pass "$1"; else fail "$1 (exit $2, wanted $3)"; fi
}

contains() { printf '%s' "$OUT" | grep -qF -- "$1"; }

# ---- a fake apt world: fake apt-mark on PATH, fake os-release files ---------
FBIN="$WORK/fakebin"
mkdir -p "$FBIN"
printf '#!/usr/bin/env bash\nprintf "git\\nzsh\\n"\n' >"$FBIN/apt-mark"
chmod +x "$FBIN/apt-mark"
printf 'ID=ubuntu\nVERSION_ID="24.04"\nID_LIKE=debian\n' >"$WORK/os-release-ubuntu"
printf 'ID=fedora\nVERSION_ID=41\n' >"$WORK/os-release-fedora"
export PATH="$FBIN:$PATH"
export HERMIT_OS_RELEASE="$WORK/os-release-ubuntu"

# ---- the fake world -------------------------------------------------------
SRC="$WORK/src_home"
DRIVE="$WORK/drive"
DST="$WORK/dst_home"
OUTSIDE="$WORK/outside"

mkdir -p "$SRC/Documents/sub/deep" "$SRC/Documents/emptydir" "$SRC/Documents/private" \
  "$SRC/Pictures" "$SRC/Videos" "$DRIVE" "$DST" "$OUTSIDE"
echo "hello" > "$SRC/Documents/a.txt"
echo "spaced" > "$SRC/Documents/my notes.txt"
echo "deep" > "$SRC/Documents/sub/deep/c.txt"
echo "secret" > "$SRC/Documents/private/s.txt"
chmod 600 "$SRC/Documents/private/s.txt"
chmod 750 "$SRC/Documents/private"
touch -d '2023-03-05 10:00:00' "$SRC/Documents/a.txt"
echo "pic" > "$SRC/Pictures/p.png"
ln -s "$SRC/Documents/a.txt" "$SRC/Pictures/link"
echo "vid" > "$SRC/Videos/ok.mp4"
echo "tabbed" > "$SRC/Videos/bad"$'\t'"name.mp4"
chmod 755 "$SRC/Documents" "$SRC/Documents/sub" "$SRC/Documents/sub/deep" \
  "$SRC/Documents/emptydir" "$SRC/Pictures" "$SRC/Videos"
# ---- backup ---------------------------------------------------------------
run "$SRC" "" backup "$DRIVE"
check_rc "backup exits 0" "$RC" 0
BK="$DRIVE/hermit-backup"
check "backup wrote files/, manifest.tsv and meta.env" test -d "$BK/files" -a -f "$BK/manifest.tsv" -a -f "$BK/meta.env"
if contains "not a regular file"; then pass "backup reports the symlink it skipped"; else fail "backup reports the symlink it skipped"; fi
check "the drive holds a copy of the spaced filename" test -f "$BK/files/Documents/my notes.txt"
check "the drive copy contains no symlinks" test -z "$(find "$BK/files" -type l)"
check "backup left no probe file behind" test -z "$(find "$DRIVE" -name '.hermit-probe.*')"

# ---- the package list --------------------------------------------------------
check "backup wrote packages.tsv: one apt row per package" test "$(cat "$BK/packages.tsv")" = "$(printf 'apt\tgit\napt\tzsh')"
check "meta.env records the source OS id" grep -qx 'SOURCE_OS_ID=ubuntu' "$BK/meta.env"
check "meta.env records the source OS version" grep -qx 'SOURCE_OS_VERSION=24.04' "$BK/meta.env"

D_FED="$WORK/drive_fedora"
mkdir -p "$D_FED"
HERMIT_OS_RELEASE="$WORK/os-release-fedora" run "$SRC" "" backup "$D_FED"
check_rc "backup on a non-apt machine still exits 0" "$RC" 0
check "a non-apt machine gets no packages.tsv" test ! -e "$D_FED/hermit-backup/packages.tsv"
check "a non-apt machine still records its OS" grep -qx 'SOURCE_OS_ID=fedora' "$D_FED/hermit-backup/meta.env"

D_BAD="$WORK/drive_badapt"
BADBIN="$WORK/badbin"
mkdir -p "$D_BAD" "$BADBIN"
printf '#!/usr/bin/env bash\nexit 1\n' >"$BADBIN/apt-mark"
chmod +x "$BADBIN/apt-mark"
PATH="$BADBIN:$PATH" run "$SRC" "" backup "$D_BAD"
check_rc "a broken apt-mark does not fail the backup" "$RC" 0
check "a broken apt-mark still saves the files" test -f "$D_BAD/hermit-backup/manifest.tsv"
check "a broken apt-mark leaves no packages.tsv" test ! -e "$D_BAD/hermit-backup/packages.tsv"
if contains "package list"; then pass "it says the package list could not be saved"; else fail "it says the package list could not be saved"; fi

# ---- dry run changes nothing ---------------------------------------------
run "$DST" "" restore "$DRIVE" --dry-run
check_rc "restore --dry-run exits 0" "$RC" 0
if contains "dry run: would copy"; then pass "dry run prints a plan"; else fail "dry run prints a plan"; fi
check "dry run leaves the new home empty" test -z "$(ls -A "$DST")"

# ---- real restore ---------------------------------------------------------
run "$DST" "" restore "$DRIVE"
check_rc "restore exits 0" "$RC" 0
check "Documents restored identically (spaces, nesting, empty folder)" diff -r "$SRC/Documents" "$DST/Documents"
check "empty folder came back" test -d "$DST/Documents/emptydir"
check "modification time is preserved" test "$(stat -c %Y "$DST/Documents/a.txt")" = "$(stat -c %Y "$SRC/Documents/a.txt")"
check "file mode 600 is preserved" test "$(stat -c %a "$DST/Documents/private/s.txt")" = 600
check "folder mode 750 is applied" test "$(stat -c %a "$DST/Documents/private")" = 750
check "Pictures: the regular file is restored" test -f "$DST/Pictures/p.png"
check "Pictures: the symlink is not restored" test ! -e "$DST/Pictures/link" -a ! -L "$DST/Pictures/link"
check "Videos: the normal file is restored" test -f "$DST/Videos/ok.mp4"
check "Videos: the tab-named file is not restored" test -z "$(find "$DST/Videos" -name $'*\t*')"

# ---- re-running is safe ---------------------------------------------------
echo "changed on the new machine" > "$DST/Documents/a.txt"
run "$DST" "" restore "$DRIVE"
check_rc "a second restore exits 0" "$RC" 0
if contains "restored 0 file(s)"; then pass "a second restore copies nothing"; else fail "a second restore copies nothing"; fi
check "an existing file is never overwritten" test "$(cat "$DST/Documents/a.txt")" = "changed on the new machine"

# ---- restore never writes outside the home --------------------------------
DST2="$WORK/dst_home2"
mkdir -p "$DST2"
ln -s "$OUTSIDE" "$DST2/Pictures"
run "$DST2" "" restore "$DRIVE"
check "a folder that is a symlink out of home is left alone" test -z "$(ls -A "$OUTSIDE")"
check "the rest of that restore still worked" test -f "$DST2/Documents/a.txt"

# ---- error paths and exit codes -------------------------------------------
run "$DST" "" restore "$WORK/no_such_drive"
check_rc "restore from a missing drive exits 3" "$RC" 3
mkdir -p "$WORK/empty_drive"
run "$DST" "" restore "$WORK/empty_drive"
check_rc "restore from a drive with no backup exits 5" "$RC" 5
run "$SRC" "" backup
check_rc "backup with no drive exits 2" "$RC" 2
run "$SRC" "" backup "$WORK/no_such_drive"
check_rc "backup to a missing drive exits 3" "$RC" 3
run "$SRC" "" --version
check_rc "--version exits 0" "$RC" 0

RO="$WORK/readonly_drive"
mkdir -p "$RO"
chmod 555 "$RO"
if [ "$(id -u)" -eq 0 ]; then
  pass "backup to a read-only drive exits 3 (skipped: running as root)"
else
  run "$SRC" "" backup "$RO"
  check_rc "backup to a read-only drive exits 3" "$RC" 3
fi
chmod 755 "$RO"

# ---- the overwrite prompt (last: it moves the backup) ---------------------
run "$SRC" "n
" backup "$DRIVE"
check_rc "answering no to the overwrite prompt exits 1" "$RC" 1
check "answering no changes nothing" test "$(find "$DRIVE" -maxdepth 1 -name 'hermit-backup.old-*' | wc -l)" -eq 0
run "$SRC" "y
" backup "$DRIVE"
check_rc "answering yes makes a fresh backup and exits 0" "$RC" 0
check "answering yes keeps a dated copy of the old backup" test "$(find "$DRIVE" -maxdepth 1 -name 'hermit-backup.old-*' | wc -l)" -eq 1

printf '\n%d failure(s)\n' "$fails"
[ "$fails" -eq 0 ]