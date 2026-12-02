# shellcheck shell=bash

cmd_weigh() {
  expect_no_args weigh "$@" || return 2

  store_load
  local n=${#SACK_ITEMS[@]}

  items_word "$n"
  printf 'The sack holds %s%d%s %s.\n' "$C_BOLD" "$n" "$C_RESET" "$REPLY"
  fullness_report "$n" "$SACK_CAPACITY"
}
