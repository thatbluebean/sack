# shellcheck shell=bash

cmd_rummage() {
  expect_no_args rummage "$@" || return 2

  store_load
  local n=${#SACK_ITEMS[@]}
  if ((n == 0)); then
    flavor EMPTY_QUIPS
    return 0
  fi

  local pick name rc
  pick=$((RANDOM % n))
  name=${SACK_ITEMS[pick]}

  store_release "$name"
  rc=$?
  case $rc in
    0)
      unset 'SACK_ITEMS[pick]'
      store_save "${SACK_ITEMS[@]}"
      flavor RUMMAGE_LINES "${C_BOLD}${name}${C_RESET}"
      ;;
    1)
      msg_warn "you grabbed '$name' but there's already one here, so it slipped back into the sack"
      return 1
      ;;
    *)
      msg_warn "couldn't move '$name' out of the sack"
      return 1
      ;;
  esac
}
