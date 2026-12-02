# shellcheck shell=bash

cmd_dump() {
  expect_no_args dump "$@" || return 2

  store_load
  if ((${#SACK_ITEMS[@]} == 0)); then
    flavor EMPTY_QUIPS
    return 0
  fi

  local rc
  store_release_all DUMP_LINES
  rc=$?

  items_word "$RELEASED"
  if ((rc == 0)); then
    msg_ok "Dumped $RELEASED $REPLY. The sack is empty now."
  else
    msg "Dumped $RELEASED $REPLY, but ${#SACK_ITEMS[@]} stayed behind in the sack."
    return 1
  fi
}
