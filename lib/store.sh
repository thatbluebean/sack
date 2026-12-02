# shellcheck shell=bash
# shellcheck disable=SC2034

# index: first line is the bottom of the sack, last line is the top.

store_init() {
  mkdir -p -- "$SACK_ITEMS_DIR" || die "couldn't create the sack at $SACK_DIR"
  [[ -e $SACK_INDEX ]] || : >"$SACK_INDEX" || die "couldn't create the sack's index"
}

store_load() {
  store_init
  local -a raw=()
  local name
  SACK_ITEMS=()
  mapfile -t raw <"$SACK_INDEX"
  for name in "${raw[@]}"; do
    if [[ -n $name && $name != */* && -f $SACK_ITEMS_DIR/$name ]]; then
      SACK_ITEMS+=("$name")
    fi
  done
}

store_save() {
  local tmp="$SACK_INDEX.tmp.$$"
  : >"$tmp" || die "couldn't write the sack's index"
  (($# == 0)) || printf '%s\n' "$@" >>"$tmp"
  mv -f -- "$tmp" "$SACK_INDEX" || die "couldn't update the sack's index"
}

# returns 0 on success, 1 if the name exists here, 2 if mv failed.
# caller updates the index.
store_release() {
  local name=$1 dest="./$1"
  if [[ -e $dest || -L $dest ]]; then
    return 1
  fi
  mv -n -- "$SACK_ITEMS_DIR/$name" "$dest" || return 2
}

# moves every item into the current directory. leftovers stay in the sack.
# sets RELEASED to the number moved. returns 1 if anything stayed behind.
store_release_all() {
  local pool=$1 name rc
  local -a stuck=()
  RELEASED=0

  for name in "${SACK_ITEMS[@]}"; do
    store_release "$name"
    rc=$?
    case $rc in
      0)
        RELEASED=$((RELEASED + 1))
        flavor "$pool" "${C_BOLD}${name}${C_RESET}"
        ;;
      1)
        msg_warn "'$name' already exists here, so it stays in the sack"
        stuck+=("$name")
        ;;
      *)
        msg_warn "couldn't move '$name' out of the sack"
        stuck+=("$name")
        ;;
    esac
  done

  SACK_ITEMS=("${stuck[@]}")
  store_save "${SACK_ITEMS[@]}"
  ((${#stuck[@]} == 0))
}
