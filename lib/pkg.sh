#!/usr/bin/env bash
# pkg_name_ok NAME
# True if NAME looks like a Debian package name: lowercase letters, digits and
# + . - : (the colon is for multiarch names like libc6:i386), starting with a
# letter or digit. Anything else is refused, in particular a leading "-", which
# apt-get would read as an option.
pkg_name_ok() {
  case "${1:-}" in
    '' | [!a-z]* | *[!a-z0-9+.:-]*) return 1 ;;
  esac
  return 0
}

pkg_list_manual() {
  local raw name
  raw=$(apt-mark showmanual 2>/dev/null) || return 1
  printf '%s\n' "$raw" | LC_ALL=C sort -s | while IFS= read -r name; do
    if pkg_name_ok "$name"; then
      printf '%s\n' "$name"
    fi
  done
}

