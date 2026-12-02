# shellcheck shell=bash

cmd_peek() {
  expect_no_args peek "$@" || return 2

  store_load
  local n=${#SACK_ITEMS[@]}
  if ((n == 0)); then
    flavor EMPTY_QUIPS
    return 0
  fi

  local show=$SACK_PEEK_COUNT i rank=1
  ((n < show)) && show=$n

  flavor PEEK_LINES
  for ((i = n - 1; i >= n - show; i--)); do
    printf '  %s%d.%s %s%s%s\n' "$C_DIM" "$rank" "$C_RESET" \
      "$C_BOLD" "${SACK_ITEMS[i]}" "$C_RESET"
    rank=$((rank + 1))
  done

  if ((n > show)); then
    msg_dim "  ...and $((n - show)) more hidden underneath"
  fi
}
