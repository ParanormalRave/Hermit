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
# The fake apt-get only writes its arguments to a log. Nothing is installed.
export APT_LOG="$WORK/apt-get.log"
cat >"$FBIN/apt-cache" <<'EOF'
#!/usr/bin/env bash
shift
for n in "$@"; do
  case "$n" in
    git) printf 'git:\n  Installed: (none)\n  Candidate: 1:2.43.0-1\n' ;;
    zsh) [ -n "${NO_ZSH:-}" ] || printf 'zsh:\n  Installed: (none)\n  Candidate: 5.9-6\n' ;;
  esac
done
EOF
# shellcheck disable=SC2016
printf '#!/usr/bin/env bash\nprintf "%%s\\n" "$*" >>"$APT_LOG"\nexit "${FAKE_GET_RC:-0}"\n' >"$FBIN/apt-get"
printf '#!/usr/bin/env bash\nexec "$@"\n' >"$FBIN/sudo"

chmod +x "$FBIN/apt-cache" "$FBIN/apt-get" "$FBIN/sudo"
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
mkdir -p "$WORK/typo_drive"                                        
run "$SRC" "" backup "$WORK/typo_drive" --nonsense                 
check_rc "backup with an unknown option exits 2" "$RC" 2           
check "and nothing was written to that drive" test ! -e "$WORK/typo_drive/hermit-backup" 
run "$SRC" "" backup "$WORK/typo_drive" extra
check_rc "backup with two drive paths exits 2" "$RC" 2
mkdir -p "$SRC/Documents/usb"
run "$SRC" "" backup "$SRC/Documents/usb"
check_rc "a drive inside a saved folder exits 3" "$RC" 3
check "and no backup was made inside it" test ! -e "$SRC/Documents/usb/hermit-backup"
ln -s "$SRC/Documents/usb" "$WORK/usb_link"
run "$SRC" "" backup "$WORK/usb_link"
check_rc "a link to a drive inside a saved folder exits 3" "$RC" 3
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

# ---- packages on restore ---------------------------------------------------
apt_calls() { if [ -e "$APT_LOG" ]; then cat "$APT_LOG"; fi; }

run "$DST" "" restore "$DRIVE" --dry-run
check_rc "dry run with packages exits 0" "$RC" 0
if contains "would install 2 package(s)"; then pass "dry run lists the packages"; else fail "dry run lists the packages"; fi
if contains "apt-get install --no-remove -- git zsh"; then pass "dry run shows the exact command"; else fail "dry run shows the exact command"; fi
run "$DST" "y
" restore "$DRIVE" --dry-run --install-packages
check "dry run wins over --install-packages" test -z "$(apt_calls)"

run "$DST" "y
" restore "$DRIVE"
check_rc "a plain restore exits 0" "$RC" 0
check "a plain restore never installs" test -z "$(apt_calls)"
if contains "--install-packages"; then pass "a plain restore says how to install"; else fail "a plain restore says how to install"; fi

run "$DST" "n
" restore "$DRIVE" --install-packages
check_rc "answering no to the install exits 0" "$RC" 0
check "answering no installs nothing" test -z "$(apt_calls)"
run "$DST" "" restore "$DRIVE" --install-packages
check "no answer at all installs nothing" test -z "$(apt_calls)"

run "$DST" "y
" restore "$DRIVE" --install-packages
check_rc "answering yes installs and exits 0" "$RC" 0
check "apt-get got exactly the planned command" test "$(apt_calls)" = "install --no-remove -- git zsh"

NO_ZSH=1 run "$DST" "y
" restore "$DRIVE" --install-packages
check_rc "a package this machine does not have exits 6" "$RC" 6
check "the available packages are still installed" test "$(apt_calls | tail -n 1)" = "install --no-remove -- git"
if contains "not available on this machine: zsh"; then pass "it names the missing package"; else fail "it names the missing package"; fi
FAKE_GET_RC=100 run "$DST" "y
" restore "$DRIVE" --install-packages
check_rc "a failing apt-get exits 6" "$RC" 6

# apt-cache itself is broken: only a run that was asked to install may fail.
BADCACHE="$WORK/badcache"
mkdir -p "$BADCACHE"
printf '#!/usr/bin/env bash\nexit 1\n' >"$BADCACHE/apt-cache"
chmod +x "$BADCACHE/apt-cache"
PATH="$BADCACHE:$PATH" run "$DST" "" restore "$DRIVE"
check_rc "a broken apt-cache does not fail a plain restore" "$RC" 0
if contains "package plan"; then pass "but it says so"; else fail "but it says so"; fi
PATH="$BADCACHE:$PATH" run "$DST" "y
" restore "$DRIVE" --install-packages
check_rc "a broken apt-cache fails --install-packages with 6" "$RC" 6

DST3="$WORK/dst_home3"
mkdir -p "$DST3"
HERMIT_OS_RELEASE="$WORK/os-release-fedora" run "$DST3" "y
" restore "$DRIVE" --install-packages
check_rc "--install-packages without apt exits 7" "$RC" 7
check "and it stops before touching any file" test -z "$(ls -A "$DST3")"
HERMIT_OS_RELEASE="$WORK/os-release-fedora" run "$DST3" "" restore "$DRIVE"
check_rc "a plain restore without apt still works" "$RC" 0
run "$DST" "y
" restore "$D_FED" --install-packages
check_rc "--install-packages with no saved list exits 5" "$RC" 5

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
