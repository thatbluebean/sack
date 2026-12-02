# shellcheck shell=bash

cmd_shake() {
  expect_no_args shake "$@" || return 2

  store_load
  local n=${#SACK_ITEMS[@]}
  if ((n == 0)); then
    flavor EMPTY_QUIPS
    return 0
  fi
  if ((n == 1)); then
    msg "There's only one thing in the sack. Shaking it changes nothing."
    return 0
  fi

  local before after i j tmp
  printf -v before '%s\n' "${SACK_ITEMS[@]}"
  # reshuffle until the order actually changes
  while :; do
    for ((i = n - 1; i > 0; i--)); do
      j=$((RANDOM % (i + 1)))
      tmp=${SACK_ITEMS[i]}
      SACK_ITEMS[i]=${SACK_ITEMS[j]}
      SACK_ITEMS[j]=$tmp
    done
    printf -v after '%s\n' "${SACK_ITEMS[@]}"
    [[ $after != "$before" ]] && break
  done

  store_save "${SACK_ITEMS[@]}"
  flavor SHAKE_LINES
}
