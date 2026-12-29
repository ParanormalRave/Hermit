#!/usr/bin/env bash
# tests/test_lib.sh — plain-bash tests for lib/. No framework.
  set -uo pipefail

  REPO=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
  FAKE_HOME=$(mktemp -d)
  export HOME=$FAKE_HOME
  safe_to_remove() {
    case "$1" in
      *..*)    return 1 ;;
      /tmp/?*) return 0 ;;
      *)       return 1 ;;
    esac
  }

  cleanup() {
    if safe_to_remove "$FAKE_HOME"; then
      rm -r -- "$FAKE_HOME"
    else
      printf 'refusing to remove %s\n' "$FAKE_HOME" >&2
    fi
  }
  trap cleanup EXIT

  fails=0
  pass() { printf 'PASS %s\n' "$1"; }
  fail() { printf 'FAIL %s\n' "$1"; fails=$((fails + 1)); }

  check_guard() {
    local expected=$1 value=$2
    local got=refused
    if safe_to_remove "$value"; then got=allowed; fi
    if [ "$got" = "$expected" ]; then
      pass "guard $expected [$value]"
    else
      fail "guard $expected [$value] (got $got)"
    fi
  }

  check_guard allowed "/tmp/tmp.AbC123"
  check_guard refused "/tmp/"
  check_guard refused "/tmp/../etc"
  check_guard refused "/tmp/x/../../home"
  check_guard refused "/etc"
  check_guard refused ""

  # shellcheck source=/dev/null
  source "$REPO/lib/common.sh"

  if (require_cmd bash) 2>/dev/null; then
    pass "require_cmd finds bash"
  else
    fail "require_cmd finds bash"
  fi

  if (require_cmd no-such-command-xyz) 2>/dev/null; then
    fail "require_cmd rejects a missing command"
  else
    pass "require_cmd rejects a missing command"
  fi

  # shellcheck source=/dev/null
  source "$REPO/lib/paths.sh"
  # shellcheck source=/dev/null
  source "$REPO/lib/manifest.sh"
  # shellcheck source=/dev/null
  source "$REPO/lib/restore.sh"
  # shellcheck source=/dev/null
  source "$REPO/lib/drive.sh"
  # shellcheck source=/dev/null
  source "$REPO/lib/pkg.sh"

  # Fix 1: a data row must contain exactly 3 tabs (4 fields).
  test_manifest_rejects_extra_field() {
    local file=$FAKE_HOME/manifest.tsv err=$FAKE_HOME/err out
    # 5 fields: f, path, empty, size, mode — four tabs.
    printf '%s\n' "$MANIFEST_HEADER" $'f\tDocs/a.txt\t\t12\t644' > "$file"
    out=$(manifest_read "$file" 2>"$err")
    if [ -z "$out" ] && grep -q 'skipping malformed line' "$err"; then
      pass "manifest_read rejects a 5-field row"
    else
      fail "manifest_read rejects a 5-field row (stdout=$out)"
    fi
  }

  # Fix 3: manifest_init writes the spec comment line before the header.
  test_manifest_init_writes_comment() {
    local file=$FAKE_HOME/init.tsv first second
    manifest_init "$file"
    first=$(sed -n '1p' "$file")
    second=$(sed -n '2p' "$file")
    if [ "$first" = "# hermit manifest v1" ] && [ "$second" = "$MANIFEST_HEADER" ]; then
      pass "manifest_init writes the comment then the header"
    else
      fail "manifest_init writes the comment then the header (line1=$first line2=$second)"
    fi
  }

  # manifest_read must still accept a manifest that starts with the comment.
  test_manifest_read_skips_comment() {
    local file=$FAKE_HOME/comment.tsv err=$FAKE_HOME/err out expected
    manifest_init "$file"
    manifest_add "$file" f 'Documents/notes/a.txt' 12 644
    expected=$'f\tDocuments/notes/a.txt\t12\t644'
    out=$(manifest_read "$file" 2>"$err")
    if [ "$out" = "$expected" ]; then
      pass "manifest_read skips the comment line"
    else
      fail "manifest_read skips the comment line (stdout=$out)"
    fi
  }

  # Fix 2: _valid_rel must reject a newline, for every caller.
  test_valid_rel_rejects_newline() {
    if _valid_rel $'a\nb'; then
      fail "_valid_rel rejects a newline"
    else
      pass "_valid_rel rejects a newline"
    fi
  }

  test_home_abs_rejects_newline() {
    local out
    if out=$(home_abs $'a\nb'); then
      fail "home_abs rejects a newline (printed: $out)"
    else
      pass "home_abs rejects a newline"
    fi
  }

  test_home_rel_rejects_newline() {
    local out
    if out=$(home_rel "$HOME/a"$'\n'"b"); then
      fail "home_rel rejects a newline (printed: $out)"
    else
      pass "home_rel rejects a newline"
    fi
  }

  # Follow-up: _valid_rel must reject a tab in a name, for every caller.
  test_valid_rel_rejects_tab() {
    if _valid_rel $'a\tb'; then
      fail "_valid_rel rejects a tab"
    else
      pass "_valid_rel rejects a tab"
    fi
  }

  test_home_abs_rejects_tab() {
    local out
    if out=$(home_abs $'a\tb'); then
      fail "home_abs rejects a tab (printed: $out)"
    else
      pass "home_abs rejects a tab"
    fi
  }

  test_home_rel_rejects_tab() {
    local out
    if out=$(home_rel "$HOME/a"$'\t'"b"); then
      fail "home_rel rejects a tab (printed: $out)"
    else
      pass "home_rel rejects a tab"
    fi
  }

  # Regression cases: these must keep behaving the same after every fix.
  test_valid_rel_regressions() {
    local p
    for p in '../x' '/abs' 'a//b' 'a/' ''; do
      if _valid_rel "$p"; then
        fail "_valid_rel rejects $(printf '%q' "$p")"
      else
        pass "_valid_rel rejects $(printf '%q' "$p")"
      fi
    done

    if _valid_rel 'Documents/notes/a.txt'; then
      pass "_valid_rel accepts a nested path"
    else
      fail "_valid_rel accepts a nested path"
    fi

    # A tab in a name would add a field to the tab-separated row.
    if _manifest_valid f $'a\tb' 1 644; then
      fail "_manifest_valid rejects a tab in the name"
    else
      pass "_manifest_valid rejects a tab in the name"
    fi
  }

  test_manifest_rejects_extra_field
  test_manifest_init_writes_comment
  test_manifest_read_skips_comment
  test_valid_rel_rejects_newline
  test_home_abs_rejects_newline
  test_home_rel_rejects_newline
  test_valid_rel_rejects_tab
  test_home_abs_rejects_tab
  test_home_rel_rejects_tab
  test_valid_rel_regressions


  BUILD_SRC="$FAKE_HOME/build_src"
  BUILD_OUT="$FAKE_HOME/built.tsv"
  mkdir -p "$BUILD_SRC/Documents/sub"
  chmod 755 "$BUILD_SRC/Documents" "$BUILD_SRC/Documents/sub"
  echo hi > "$BUILD_SRC/Documents/my notes.txt"
  echo x > "$BUILD_SRC/Documents/sub/a.txt"
  chmod 644 "$BUILD_SRC/Documents/my notes.txt"
  chmod 600 "$BUILD_SRC/Documents/sub/a.txt"
  touch "$BUILD_SRC/Documents/tab"$'\t'"name.txt"

  manifest_build "$BUILD_SRC" "$BUILD_OUT" 2>/dev/null
  rows=$(manifest_read "$BUILD_OUT" 2>/dev/null)

  has_row() { printf '%s\n' "$rows" | grep -qxF -- "$1"; }

  if has_row $'f\tDocuments/my notes.txt\t3\t644'; then
    pass "manifest_build records a file with size and mode"
  else
    fail "manifest_build records a file with size and mode"
  fi

  if has_row $'d\tDocuments/sub\t0\t755'; then
    pass "manifest_build records a directory with size 0"
  else
    fail "manifest_build records a directory with size 0"
  fi

  if has_row $'f\tDocuments/sub/a.txt\t2\t600'; then
    pass "manifest_build keeps mode 600"
  else
    fail "manifest_build keeps mode 600"
  fi

  if printf '%s\n' "$rows" | grep -qF 'tab'; then
    fail "manifest_build skips a name containing a tab"
  else
    pass "manifest_build skips a name containing a tab"
  fi

  docs_line=$(printf '%s\n' "$rows" | grep -nF $'d\tDocuments\t' | head -1 | cut -d: -f1)
  sub_line=$(printf '%s\n' "$rows" | grep -nF $'d\tDocuments/sub\t' | head -1 | cut -d: -f1)
  if [ "${docs_line:-99}" -lt "${sub_line:-0}" ]; then
    pass "manifest_build lists a parent before its child"
  else
    fail "manifest_build lists a parent before its child"
  fi

  META_OUT="$FAKE_HOME/meta.env"
  meta_write "$META_OUT" "0.1.0-test" "tester" "/home/tester" 2>/dev/null

  if grep -qx 'HERMIT_VERSION=0.1.0-test' "$META_OUT" 2>/dev/null &&
    grep -qx 'SOURCE_USER=tester' "$META_OUT" &&
    grep -qx 'SOURCE_HOME=/home/tester' "$META_OUT"; then
    pass "meta_write records version, user and home"
  else
    fail "meta_write records version, user and home"
  fi

  if grep -qE '^BACKUP_DATE=[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$' "$META_OUT" 2>/dev/null; then
    pass "meta_write writes an ISO 8601 UTC date"
  else
    fail "meta_write writes an ISO 8601 UTC date"
  fi

  if meta_write "$META_OUT" "x" $'bad\nuser' "/h" 2>/dev/null; then
    fail "meta_write rejects a newline in a value"
  else
    pass "meta_write rejects a newline in a value"
  fi

  ( die 42 "boom" ) 2>/dev/null
  code=$?
  if [ "$code" -eq 42 ]; then
    pass "die exits with the code it is given"
  else
    fail "die exits with the code it is given"
  fi

  msg=$( ( die 3 "drive gone" ) 2>&1 )
  if [ "$msg" = "[hermit] ERROR: drive gone" ]; then
    pass "die prints the message on stderr"
  else
    fail "die prints the message on stderr"
  fi

  ( require_cmd no-such-command-xyz ) 2>/dev/null
  code=$?
  if [ "$code" -eq 7 ]; then
    pass "require_cmd exits 7 when a tool is missing"
  else
    fail "require_cmd exits 7 when a tool is missing"
  fi

  ( error "x" ) 2>/dev/null
  code=$?
  if [ "$code" -eq 1 ]; then
    pass "error still exits 1"
  else
    fail "error still exits 1"
  fi

  table="${EX_USAGE:-?}.${EX_DRIVE:-?}.${EX_SPACE:-?}.${EX_BACKUP:-?}.${EX_PARTIAL:-?}.${EX_DEPENDENCY:-?}"
  if [ "$table" = "2.3.4.5.6.7" ]; then
    pass "exit code table is stable"
  else
    fail "exit code table is stable (got $table)"
  fi

  PLAN_BACKUP="$FAKE_HOME/plan_backup"
  mkdir -p "$PLAN_BACKUP/files/Documents/sub" "$PLAN_BACKUP/files/Videos"
  echo a > "$PLAN_BACKUP/files/Documents/new.txt"
  echo b > "$PLAN_BACKUP/files/Documents/have.txt"
  echo c > "$PLAN_BACKUP/files/Documents/sub/deep.txt"
  manifest_init "$PLAN_BACKUP/manifest.tsv"
  manifest_add "$PLAN_BACKUP/manifest.tsv" d Documents 0 755
  manifest_add "$PLAN_BACKUP/manifest.tsv" f Documents/new.txt 2 644
  manifest_add "$PLAN_BACKUP/manifest.tsv" f Documents/have.txt 2 644
  manifest_add "$PLAN_BACKUP/manifest.tsv" f Documents/gone.txt 2 644
  manifest_add "$PLAN_BACKUP/manifest.tsv" d Documents/sub 0 755
  manifest_add "$PLAN_BACKUP/manifest.tsv" f Documents/sub/deep.txt 2 644
  manifest_add "$PLAN_BACKUP/manifest.tsv" d Videos 0 755
  manifest_add "$PLAN_BACKUP/manifest.tsv" d Linked 0 755
  manifest_add "$PLAN_BACKUP/manifest.tsv" f Linked/x.txt 2 644

  mkdir -p "$HOME/Documents" "$HOME/real_elsewhere"
  echo old > "$HOME/Documents/have.txt"
  ln -s "$HOME/real_elsewhere" "$HOME/Linked"

  plan=$(restore_plan "$PLAN_BACKUP" 2>/dev/null)
  has_plan() { printf '%s\n' "$plan" | grep -qxF -- "$1"; }
  check_plan() { if has_plan "$1"; then pass "restore_plan: $2"; else fail "restore_plan: $2"; fi; }
  check_plan $'have-dir\td\tDocuments' "an existing folder needs nothing"
  check_plan $'copy\tf\tDocuments/new.txt' "a missing file is copied"
  check_plan $'skip-exists\tf\tDocuments/have.txt' "an existing file is never overwritten"
  check_plan $'skip-missing\tf\tDocuments/gone.txt' "a file absent from the backup is skipped"
  check_plan $'mkdir\td\tDocuments/sub' "a missing folder is created"
  check_plan $'copy\tf\tDocuments/sub/deep.txt' "a file in a new folder is copied"
  check_plan $'mkdir\td\tVideos' "a missing top-level folder is created"
  check_plan $'conflict\td\tLinked' "a symlink where a folder belongs is a conflict"
  check_plan $'blocked\tf\tLinked/x.txt' "files inside a conflict are blocked"
  if [ ! -e "$HOME/Documents/new.txt" ] && [ ! -d "$HOME/Videos" ]; then
    pass "restore_plan changes nothing on disk"
  else
    fail "restore_plan changes nothing on disk"
  fi

  AB="$FAKE_HOME/apply_backup"
  AH="$FAKE_HOME/apply_home"
  OUTSIDE="$FAKE_HOME/outside"
  mkdir -p "$AB/files/Documents/sub" "$AB/files/Escape" "$AH/Documents" "$OUTSIDE"
  echo new > "$AB/files/Documents/new.txt"
  echo fresh > "$AB/files/Documents/have.txt"
  echo deep > "$AB/files/Documents/sub/deep.txt"
  echo evil > "$AB/files/Escape/x.txt"
  touch -d '2023-03-05 10:00:00' "$AB/files/Documents/new.txt"
  manifest_init "$AB/manifest.tsv"
  manifest_add "$AB/manifest.tsv" d Documents 0 755
  manifest_add "$AB/manifest.tsv" f Documents/new.txt 4 644
  manifest_add "$AB/manifest.tsv" f Documents/have.txt 6 644
  manifest_add "$AB/manifest.tsv" d Documents/sub 0 755
  manifest_add "$AB/manifest.tsv" f Documents/sub/deep.txt 5 644
  manifest_add "$AB/manifest.tsv" f Escape/x.txt 5 644
  echo old > "$AH/Documents/have.txt"
  ln -s "$OUTSIDE" "$AH/Escape"

  ( HOME="$AH"; restore_apply "$AB" ) >/dev/null 2>&1
  code=$?

  if [ "$(cat "$AH/Documents/new.txt" 2>/dev/null)" = "new" ]; then pass "restore_apply copies a missing file"; else fail "restore_apply copies a missing file"; fi
  if [ "$(cat "$AH/Documents/sub/deep.txt" 2>/dev/null)" = "deep" ]; then pass "restore_apply creates a folder and fills it"; else fail "restore_apply creates a folder and fills it"; fi
  if [ "$(stat -c %Y "$AH/Documents/new.txt" 2>/dev/null)" = "$(stat -c %Y "$AB/files/Documents/new.txt")" ]; then pass "restore_apply keeps the modification time"; else fail "restore_apply keeps the modification time"; fi
  if [ "$(cat "$AH/Documents/have.txt")" = "old" ]; then pass "restore_apply never overwrites an existing file"; else fail "restore_apply never overwrites an existing file"; fi
  if [ ! -e "$OUTSIDE/x.txt" ]; then pass "restore_apply refuses to write through a symlink out of home"; else fail "restore_apply refuses to write through a symlink out of home"; fi
  if [ "$code" -eq 6 ]; then pass "restore_apply exits 6 when something was refused"; else fail "restore_apply exits 6 when something was refused (got $code)"; fi

  AB2="$FAKE_HOME/apply_backup2"
  AH2="$FAKE_HOME/apply_home2"
  mkdir -p "$AB2/files/Pictures" "$AH2"
  echo p > "$AB2/files/Pictures/p.txt"
  manifest_init "$AB2/manifest.tsv"
  manifest_add "$AB2/manifest.tsv" d Pictures 0 755
  manifest_add "$AB2/manifest.tsv" f Pictures/p.txt 2 644
  ( HOME="$AH2"; restore_apply "$AB2" ) >/dev/null 2>&1; code1=$?
  ( HOME="$AH2"; restore_apply "$AB2" ) >/dev/null 2>&1; code2=$?
  if [ "$code1" -eq 0 ] && [ "$code2" -eq 0 ] && [ "$(cat "$AH2/Pictures/p.txt")" = "p" ]; then
    pass "restore_apply exits 0 on a clean run, and again on a re-run"
  else
    fail "restore_apply clean run (got $code1 and $code2)"
  fi

  msg=$( ( HERMIT_COLOR=always die 3 "boom" ) 2>&1 )
  if [ "$msg" = $'\033[31m[hermit] ERROR:\033[0m boom' ]; then pass "die is red when color is forced on"; else fail "die is red when color is forced on"; fi

  msg=$( ( HERMIT_COLOR=always warn "careful" ) 2>&1 )
  if [ "$msg" = $'\033[33m[hermit] WARN:\033[0m careful' ]; then pass "warn is yellow when color is forced on"; else fail "warn is yellow when color is forced on"; fi

  msg=$( ( HERMIT_COLOR=always ok "done" ) 2>&1 )
  if [ "$msg" = $'\033[32m[hermit] OK:\033[0m done' ]; then pass "ok is green when color is forced on"; else fail "ok is green when color is forced on"; fi

  msg=$( ( HERMIT_COLOR=never warn "careful" ) 2>&1 )
  if [ "$msg" = "[hermit] WARN: careful" ]; then pass "color can be forced off"; else fail "color can be forced off"; fi

  msg=$( ( warn "careful" ) 2>&1 )
  if [ "$msg" = "[hermit] WARN: careful" ]; then pass "no color when output is not a terminal"; else fail "no color when output is not a terminal"; fi

  msg=$( ( HERMIT_COLOR=always info "plain" ) 2>&1 )
  if [ "$msg" = "[hermit] plain" ]; then pass "info stays uncolored"; else fail "info stays uncolored"; fi

  AB3="$FAKE_HOME/modes_backup"
  AH3="$FAKE_HOME/modes_home"
  mkdir -p "$AB3/files/Locked" "$AB3/files/Private" "$AB3/files/Existing" "$AH3/Existing"
  echo inside > "$AB3/files/Locked/f.txt"
  manifest_init "$AB3/manifest.tsv"
  manifest_add "$AB3/manifest.tsv" d Locked 0 555
  manifest_add "$AB3/manifest.tsv" f Locked/f.txt 7 644
  manifest_add "$AB3/manifest.tsv" d Private 0 750
  manifest_add "$AB3/manifest.tsv" d Existing 0 700
  chmod 755 "$AH3/Existing"

  ( HOME="$AH3"; restore_apply "$AB3" ) >/dev/null 2>&1
  code=$?

  if [ "$(cat "$AH3/Locked/f.txt" 2>/dev/null)" = "inside" ]; then pass "a read-only folder still gets its files"; else fail "a read-only folder still gets its files"; fi
  if [ "$(stat -c %a "$AH3/Locked" 2>/dev/null)" = "555" ]; then pass "a created folder gets its recorded mode (555)"; else fail "a created folder gets its recorded mode (555)"; fi
  if [ "$(stat -c %a "$AH3/Private" 2>/dev/null)" = "750" ]; then pass "a created folder gets its recorded mode (750)"; else fail "a created folder gets its recorded mode (750)"; fi
  if [ "$(stat -c %a "$AH3/Existing")" = "755" ]; then pass "an existing folder keeps its mode"; else fail "an existing folder keeps its mode"; fi
  if [ "$code" -eq 0 ]; then pass "restore_apply exits 0 when modes are applied"; else fail "restore_apply exits 0 when modes are applied (got $code)"; fi

  chmod -R u+w "$AH3"

  check_val() {
    if [ "$2" = "$3" ]; then pass "$1"; else fail "$1 (expected [$2], got [$3])"; fi
  }

  D_OK="$FAKE_HOME/drive_ok"
  mkdir -p "$D_OK"
  if drive_probe "$D_OK" 2>/dev/null && [ -z "$(ls -A "$D_OK")" ]; then pass "drive_probe succeeds on a writable folder and leaves nothing behind"; else fail "drive_probe succeeds on a writable folder and leaves nothing behind"; fi

  if drive_probe "$FAKE_HOME/no_such_folder" 2>/dev/null; then fail "drive_probe fails on a missing folder"; else pass "drive_probe fails on a missing folder"; fi

  D_RO="$FAKE_HOME/drive_ro"
  mkdir -p "$D_RO"
  chmod 555 "$D_RO"
  if [ "$(id -u)" -eq 0 ]; then
    pass "drive_probe fails on a read-only folder (skipped: running as root)"
  elif drive_probe "$D_RO" 2>/dev/null; then
    fail "drive_probe fails on a read-only folder"
  else
    pass "drive_probe fails on a read-only folder"
  fi
  chmod 755 "$D_RO"

  free=$(drive_free_bytes "$FAKE_HOME" 2>/dev/null)
  case "$free" in
    '' | *[!0-9]*) fail "drive_free_bytes returns a number (got [$free])" ;;
    *) pass "drive_free_bytes returns a number" ;;
  esac

  if space_ok 1000 900; then pass "space_ok accepts when free covers need plus 5%"; else fail "space_ok accepts when free covers need plus 5%"; fi
  if space_ok 1000 960; then fail "space_ok refuses when the 5% margin does not fit"; else pass "space_ok refuses when the 5% margin does not fit"; fi
  if space_ok 1000 0; then pass "space_ok accepts a zero-byte backup"; else fail "space_ok accepts a zero-byte backup"; fi
  if space_ok abc 10; then fail "space_ok refuses a non-number"; else pass "space_ok refuses a non-number"; fi

  for fs in vfat exfat ntfs fuseblk; do
    if fs_is_lossy "$fs"; then pass "fs_is_lossy flags $fs"; else fail "fs_is_lossy flags $fs"; fi
  done
  for fs in ext4 btrfs xfs ""; do
    if fs_is_lossy "$fs"; then fail "fs_is_lossy accepts [$fs]"; else pass "fs_is_lossy accepts [$fs]"; fi
  done

  SZ="$FAKE_HOME/size_src"
  mkdir -p "$SZ/a/b"
  head -c 1000 /dev/zero > "$SZ/a/one.bin"
  head -c 500 /dev/zero > "$SZ/a/b/two.bin"
  ln -s "$SZ/a/one.bin" "$SZ/a/link"
  check_val "backup_size_bytes sums file sizes and ignores folders and symlinks" 1500 "$(backup_size_bytes "$SZ")"
  check_val "backup_size_bytes is 0 for a missing folder" 0 "$(backup_size_bytes "$FAKE_HOME/nope")"

  check_val "rsync exit 0 is success" 0 "$(rsync_exit_to_hermit 0)"
  check_val "rsync exit 24 (files vanished) is only a warning" 0 "$(rsync_exit_to_hermit 24)"
  check_val "rsync exit 23 is a partial backup" 6 "$(rsync_exit_to_hermit 23)"
  check_val "rsync exit 11 is a drive problem" 3 "$(rsync_exit_to_hermit 11)"
  check_val "rsync exit 12 is a drive problem" 3 "$(rsync_exit_to_hermit 12)"
  check_val "an unknown rsync exit is a plain failure" 1 "$(rsync_exit_to_hermit 5)"

  # ---- pkg_manager: a fake os-release file, never the real one ----
  OSR="$FAKE_HOME/os-release"
  osr() { printf '%b' "$1" >"$OSR"; pkg_manager "$OSR"; }
  check_val "pkg_manager: Ubuntu is apt" apt "$(osr 'ID=ubuntu\nID_LIKE=debian\n')"
  check_val "pkg_manager: Debian is apt" apt "$(osr 'ID=debian\n')"
  check_val "pkg_manager: a quoted ID still works" apt "$(osr 'ID="ubuntu"\n')"
  check_val "pkg_manager: Mint (ID_LIKE lists ubuntu debian) is apt" apt "$(osr 'ID=linuxmint\nID_LIKE="ubuntu debian"\n')"
  check_val "pkg_manager: no newline at the end of the file" apt "$(osr 'ID=debian')"
  check_val "pkg_manager: Fedora is unknown" unknown "$(osr 'ID=fedora\n')"
  check_val "pkg_manager: notdebian is not debian" unknown "$(osr 'ID=notdebian\n')"
  check_val "pkg_manager: an empty file is unknown" unknown "$(osr '')"
  check_val "pkg_manager: a missing file is unknown" unknown "$(pkg_manager "$FAKE_HOME/no-such-file")"
  PWNED="$FAKE_HOME/pwned"
  osr "ID=fedora\nX=\$(touch $PWNED)\n" >/dev/null
  if [ -e "$PWNED" ]; then fail "pkg_manager: it must never run the file"; else pass "pkg_manager: it never runs the file"; fi

  # ---- pkg_list_manual: a fake apt-mark stands in for the real one ----
  BIN="$FAKE_HOME/bin"
  mkdir -p "$BIN"
  # shellcheck disable=SC2016
  printf '#!/usr/bin/env bash\ncat "%s/apt-mark.out"\nexit "${FAKE_APT_RC:-0}"\n' "$FAKE_HOME" >"$BIN/apt-mark"
  chmod +x "$BIN/apt-mark"
  pkgs() { printf '%b' "$1" >"$FAKE_HOME/apt-mark.out"; PATH="$BIN:$PATH" pkg_list_manual | tr '\n' ' '; }
  check_val "pkg_list_manual: sorted, no duplicates, no blank lines" "curl git zsh " "$(pkgs 'zsh\ngit\n\ncurl\ngit\n')"
  check_val "pkg_list_manual: a name that starts with a digit is kept" "0ad " "$(pkgs '0ad\n')"
  check_val "pkg_list_manual: a multiarch name is kept" "libc6:i386 " "$(pkgs 'libc6:i386\n')"
  check_val "pkg_list_manual: a name that looks like an option is dropped" "git " "$(pkgs '--yes\n-o\ngit\n')"
  # shellcheck disable=SC2016
  check_val "pkg_list_manual: names with spaces or shell characters are dropped" "git " "$(pkgs 'bad name\ngit;reboot\n$(id)\ngit\n')"
  check_val "pkg_list_manual: a name with an uppercase letter anywhere is dropped" "git " "$(pkgs 'Git\ngIt\ngit\n')"
  check_val "pkg_list_manual: an empty list prints nothing" "" "$(pkgs '')"
  printf 'git\n' >"$FAKE_HOME/apt-mark.out"
  out=$(FAKE_APT_RC=1 PATH="$BIN:$PATH" pkg_list_manual)
  rc=$?
  check_val "pkg_list_manual: a failing apt-mark is a failure" 1 "$rc"
  check_val "pkg_list_manual: a failing apt-mark prints nothing" "" "$out"
  mkdir -p "$FAKE_HOME/nobin"
  out=$(PATH="$FAKE_HOME/nobin" pkg_list_manual)
  rc=$?
  check_val "pkg_list_manual: a missing apt-mark is a failure" 1 "$rc"

  # ---- pkg_write_list: the rows that go into packages.tsv ----
PL="$FAKE_HOME/packages.tsv"
printf 'zsh\ngit\n' >"$FAKE_HOME/apt-mark.out"
PATH="$BIN:$PATH" pkg_write_list apt "$PL"
check_val "pkg_write_list: one row per package, tab-separated, sorted" "$(printf 'apt\tgit\napt\tzsh')" "$(cat "$PL")"
printf '' >"$FAKE_HOME/apt-mark.out"
PATH="$BIN:$PATH" pkg_write_list apt "$PL"
rc=$?
check_val "pkg_write_list: an empty list succeeds" 0 "$rc"
check_val "pkg_write_list: an empty list writes an empty file" 0 "$(wc -c <"$PL" | tr -d ' ')"
printf 'git\n' >"$FAKE_HOME/apt-mark.out"
PL2="$FAKE_HOME/packages2.tsv"
FAKE_APT_RC=1 PATH="$BIN:$PATH" pkg_write_list apt "$PL2"
rc=$?
check_val "pkg_write_list: a failing apt-mark is a failure" 1 "$rc"
if [ -e "$PL2" ]; then fail "pkg_write_list: a failure leaves no file behind"; else pass "pkg_write_list: a failure leaves no file behind"; fi
PL3="$FAKE_HOME/packages3.tsv"
PATH="$BIN:$PATH" pkg_write_list dnf "$PL3"
rc=$?
check_val "pkg_write_list: an unsupported manager is a failure" 1 "$rc"
if [ -e "$PL3" ]; then fail "pkg_write_list: an unsupported manager writes nothing"; else pass "pkg_write_list: an unsupported manager writes nothing"; fi

# ---- pkg_os_field: one value out of os-release ----
osf() { printf '%b' "$2" >"$OSR"; pkg_os_field "$1" "$OSR"; }
check_val "pkg_os_field: ID" ubuntu "$(osf ID 'ID=ubuntu\nVERSION_ID="24.04"\n')"
check_val "pkg_os_field: a quoted VERSION_ID loses its quotes" 24.04 "$(osf VERSION_ID 'ID=ubuntu\nVERSION_ID="24.04"\n')"
check_val "pkg_os_field: a missing key prints nothing" "" "$(osf VERSION_ID 'ID=ubuntu\n')"
check_val "pkg_os_field: the key must match exactly" "" "$(osf ID 'XID=foo\nID_LIKE=debian\n')"
check_val "pkg_os_field: a value with a space is dropped" "" "$(osf ID 'ID=my os\n')"
check_val "pkg_os_field: a value with shell characters is dropped" "" "$(osf ID 'ID=a;b\n')"
check_val "pkg_os_field: a missing file prints nothing" "" "$(pkg_os_field ID "$FAKE_HOME/no-such-file")"
check_val "pkg_os_field: no newline at the end of the file" debian "$(osf ID 'ID=debian')"

# ---- meta_write: the source OS lines ----
META2="$FAKE_HOME/meta2.env"
meta_write "$META2" "0.2.0-test" "tester" "/home/tester" "ubuntu" "24.04" 2>/dev/null
check_val "meta_write records the source OS id" 1 "$(grep -cx 'SOURCE_OS_ID=ubuntu' "$META2")"
check_val "meta_write records the source OS version" 1 "$(grep -cx 'SOURCE_OS_VERSION=24.04' "$META2")"
meta_write "$META2" "x" "tester" "/h" 2>/dev/null
check_val "meta_write leaves the OS lines out when none is given" 0 "$(grep -c 'SOURCE_OS' "$META2")"
if meta_write "$META2" "x" "u" "/h" $'bad\nos' "1" 2>/dev/null; then fail "meta_write rejects a newline in the OS id"; else pass "meta_write rejects a newline in the OS id"; fi


# ---- pkg_read_list: reading packages.tsv back from a drive we do not trust ----
PT="$FAKE_HOME/in.tsv"
rl() { printf '%b' "$1" >"$PT"; pkg_read_list "$PT" 2>/dev/null | tr '\n' ' '; }
check_val "pkg_read_list: names come back sorted and unique" "git zsh " "$(rl 'apt\tzsh\napt\tgit\napt\tgit\n')"
check_val "pkg_read_list: a row for another manager is skipped" "git " "$(rl 'apt\tgit\ndnf\tvim\n')"
check_val "pkg_read_list: a name that looks like an option is skipped" "git " "$(rl 'apt\t--yes\napt\t-o\napt\tgit\n')"
# shellcheck disable=SC2016
check_val "pkg_read_list: names with spaces or shell characters are skipped" "git " "$(rl 'apt\tbad name\napt\tgit;reboot\napt\t$(id)\napt\tgit\n')"
check_val "pkg_read_list: an uppercase name is skipped" "git " "$(rl 'apt\tGit\napt\tgit\n')"
check_val "pkg_read_list: a row with an extra field is skipped" "git " "$(rl 'apt\tgit\textra\napt\tgit\n')"
check_val "pkg_read_list: a row with an empty name is skipped" "git " "$(rl 'apt\t\napt\t\tvim\napt\tgit\n')"
check_val "pkg_read_list: a row with no tab is skipped" "git " "$(rl 'aptvim\napt\tgit\n')"
check_val "pkg_read_list: blank lines are ignored" "git " "$(rl '\n\napt\tgit\n\n')"
check_val "pkg_read_list: no newline at the end of the file" "git " "$(rl 'apt\tgit')"
check_val "pkg_read_list: an empty file prints nothing" "" "$(rl '')"
printf 'apt\tgit\ndnf\tvim\napt\t--yes\napt\ta\tb\n' >"$PT"
check_val "pkg_read_list: it reports how many rows it skipped" 1 "$(pkg_read_list "$PT" 2>&1 >/dev/null | grep -c 'skipped 3 ')"
printf 'apt\tgit\n' >"$PT"
check_val "pkg_read_list: a clean file prints no warning" "" "$(pkg_read_list "$PT" 2>&1 >/dev/null)"
printf 'apt\t\033[31mevil\n' >"$PT"
check_val "pkg_read_list: it never prints the text of a bad row" 0 "$(pkg_read_list "$PT" 2>&1 | grep -c 'evil')"
pkg_read_list "$FAKE_HOME/no-such-file" >/dev/null 2>&1
check_val "pkg_read_list: a missing file is a failure" 1 "$?"

# ---- pkg_available and pkg_plan: a fake apt-cache knows three packages ----
cat >"$BIN/apt-cache" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$*" >>"$HOME/apt-cache.log"
case "$2" in
  git) printf 'git:\n  Installed: (none)\n  Candidate: 1:2.43.0-1\n' ;;
  zsh) printf 'zsh:\n  Installed: (none)\n  Candidate: 5.9-6\n' ;;
  ghost) printf 'ghost:\n  Installed: (none)\n  Candidate: (none)\n' ;;
esac
EOF
chmod +x "$BIN/apt-cache"
avail() { PATH="$BIN:$PATH" pkg_available "$1"; echo $?; }
check_val "pkg_available: a package with a candidate is available" 0 "$(avail git)"
check_val "pkg_available: a candidate of (none) is not available" 1 "$(avail ghost)"
check_val "pkg_available: an unknown package is not available" 1 "$(avail nosuchpkg)"
: >"$FAKE_HOME/apt-cache.log"
check_val "pkg_available: an unsafe name is refused" 1 "$(avail '--yes')"
check_val "pkg_available: apt-cache is never asked about an unsafe name" 0 "$(wc -c <"$FAKE_HOME/apt-cache.log" | tr -d ' ')"
check_val "pkg_available: a missing apt-cache is not available" 1 "$(PATH="$FAKE_HOME/nobin" pkg_available git; echo $?)"
printf 'apt\tzsh\napt\tghost\napt\tgit\napt\t--yes\n' >"$PT"
plan_rows() { PATH="$BIN:$PATH" pkg_plan "$PT" 2>/dev/null | tr '\t\n' ': '; }
check_val "pkg_plan: install or missing for each safe package, sorted" "missing:ghost install:git install:zsh " "$(plan_rows)"
check_val "pkg_plan: an unsafe row never reaches the plan" 0 "$(plan_rows | grep -c yes)"
printf '' >"$PT"
check_val "pkg_plan: an empty file gives an empty plan" "" "$(plan_rows)"
PATH="$BIN:$PATH" pkg_plan "$FAKE_HOME/no-such-file" >/dev/null 2>&1
check_val "pkg_plan: a missing file is a failure" 1 "$?"


PL4="$FAKE_HOME/packages4.tsv"
ln -s /dev/full "$PL4"
PATH="$BIN:$PATH" pkg_write_list apt "$PL4" 2>/dev/null
check_val "pkg_write_list: a full drive is a failure" 1 "$?"
if [ -L "$PL4" ]; then fail "pkg_write_list: a full drive leaves no half-written file"; else pass "pkg_write_list: a full drive leaves no half-written file"; fi


  # ---- add new tests ABOVE this line ----
  printf '\n%d failure(s)\n' "$fails"
  [ "$fails" -eq 0 ]