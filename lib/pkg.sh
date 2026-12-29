#!/usr/bin/env bash
# lib/pkg.sh — package lists: detect the package manager, capture, check, install.


pkg_manager() {
  local file=${1:-/etc/os-release}
  local key value id="" like=""

  if [ ! -r "$file" ]; then
    printf 'unknown\n'
    return 0
  fi

  while IFS='=' read -r key value || [ -n "$key" ]; do
    value=${value#[\"\']}
    value=${value%[\"\']}
    case "$key" in
      ID) id=$value ;;
      ID_LIKE) like=$value ;;
    esac
  done <"$file"

  case " $id $like " in
    *" debian "* | *" ubuntu "* ) printf 'apt\n' ;;
    *) printf 'unknown\n' ;;
  esac
}

# pkg_name_ok NAME
# True if NAME looks like a Debian package name: lowercase letters, digits and
# + . - : (the colon is for multiarch names like libc6:i386), starting with a
# letter or digit. Anything else is refused, in particular a leading "-", which
# apt-get would read as an option, and a trailing "-", which means "remove".
pkg_name_ok() {
  case "${1:-}" in
    '' | [!a-z0-9]* | *[!a-z0-9+.:-]* | *-) return 1 ;;
  esac
  return 0
}

pkg_list_manual() {
  local raw name
  raw=$(apt-mark showmanual 2>/dev/null) || return 1
  printf '%s\n' "$raw" | LC_ALL=C sort -su | while IFS= read -r name; do
    if pkg_name_ok "$name"; then
      printf '%s\n' "$name"
    fi
  done
}

# pkg_write_list MANAGER FILE
# Writes the manually installed packages to FILE as MANAGER<TAB>NAME rows.
# Only apt is supported for now. On any failure FILE is not left behind.
pkg_write_list(){
  local manager=${1:-} file=${2:-}
  local list name
  [ "$manager" = "apt" ] || return 1
  [ -n "$file" ] || return 1
  
  list=$(pkg_list_manual) || return 1
  : >"$file" || return 1

  while IFS= read -r name; do   
  [ -n "$name" ] || continue 
    printf '%s\t%s\n' "$manager" "$name" >> "$file" || { rm -f -- "$file"; return 1; }
  done <<< "$list"
}

# pkg_os_field KEY [OS_RELEASE_FILE]
# Prints the value of KEY (for example ID or VERSION_ID) from os-release, or
# nothing if it is missing or looks odd. Reads the file as plain data, never
# runs it. Only letters, digits . _ - are accepted in the value.
pkg_os_field(){
  local want=${1:-} file=${2:-/etc/os-release}
  local key value
  [ -n "$want" ] || return 1
  [ -r "$file" ] || return 0 

  while IFS='=' read -r key value || [ -n "$key" ]; do
  if [ "$key" = "$want" ];then
    value=${value#[\"\']}
    value=${value%[\"\']} 
    case "$value" in
       *[!A-Za-z0-9._-]* ) value="" ;;
      esac
      printf '%s\n' "$value"
      return 0
    fi
  done <"$file"
  return 0
}


# pkg_read_list FILE
# Reads a packages.tsv (rows of MANAGER<TAB>NAME) and prints the safe apt names,
# sorted, one per line. The file came from a drive, so every row is checked
# again. Only the COUNT of skipped rows is reported, never their text.
pkg_read_list() {
  local file=${1:-} line manager name out="" bad=0

  [ -r "$file" ] || return 1

  while IFS= read -r line || [ -n "$line" ]; do
    [ -n "$line" ] || continue
    case "$line" in
      *$'\t'*) ;;
      *) bad=$((bad + 1)); continue ;;
    esac
    manager=${line%%$'\t'*}
    name=${line#*$'\t'}
    if [ "$manager" = apt ] && pkg_name_ok "$name"; then
      out+="$name"$'\n'
    else
      bad=$((bad + 1))
    fi
  done <"$file"

  [ "$bad" -eq 0 ] || warn "skipped $bad unsafe or unsupported package rows"
  [ -z "$out" ] || printf '%s' "$out" | LC_ALL=C sort -u
}

# pkg_plan FILE
# Prints one row per safe package in FILE, sorted by name:
#   have<TAB>NAME      already installed here
#   install<TAB>NAME   apt on this machine can install it
#   missing<TAB>NAME   apt on this machine does not know it
# Asks apt about all the names in one call: one call per name is very slow.
# apt treats a "." as a search pattern, so only exact names from its answer count.
pkg_plan() {
  local file=${1:-} names answer line name=""
  local -a list=()
  local -A installed=() candidate=()

  names=$(pkg_read_list "$file") || return 1
  [ -n "$names" ] || return 0
  mapfile -t list <<<"$names"

  answer=$(LC_ALL=C apt-cache policy "${list[@]}" 2>/dev/null) || return 1
  while IFS= read -r line; do
    case "$line" in
      '  Installed: '*) installed[${name:-?}]=${line#'  Installed: '} ;;
      '  Candidate: '*) candidate[${name:-?}]=${line#'  Candidate: '} ;;
      [!' ']*:) name=${line%:} ;;
    esac
  done <<<"$answer"

  for name in "${list[@]}"; do
    if [ "${installed[$name]:-(none)}" != "(none)" ]; then
      printf 'have\t%s\n' "$name"
    elif [ "${candidate[$name]:-(none)}" != "(none)" ]; then
      printf 'install\t%s\n' "$name"
    else
      printf 'missing\t%s\n' "$name"
    fi
  done
}
