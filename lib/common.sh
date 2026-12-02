# shellcheck shell=bash
# shellcheck disable=SC2034

SACK_DEFAULT_CAPACITY=10
SACK_PEEK_COUNT=3

# no color if NO_COLOR is set. stdout and stderr are checked separately.
init_colors() {
  C_RESET='' C_BOLD='' C_DIM='' C_RED='' C_GREEN='' C_YELLOW='' C_CYAN=''
  E_RESET='' E_RED='' E_YELLOW=''

  if [[ -n ${NO_COLOR:-} ]]; then
    return 0
  fi
  if [[ -t 1 ]]; then
    C_RESET=$'\033[0m' C_BOLD=$'\033[1m' C_DIM=$'\033[2m'
    C_RED=$'\033[31m' C_GREEN=$'\033[32m' C_YELLOW=$'\033[33m' C_CYAN=$'\033[36m'
  fi
  if [[ -t 2 ]]; then
    E_RESET=$'\033[0m' E_RED=$'\033[31m' E_YELLOW=$'\033[33m'
  fi
}
init_colors

msg() { printf '%s\n' "$*"; }
msg_dim() { printf '%s%s%s\n' "$C_DIM" "$*" "$C_RESET"; }
msg_ok() { printf '%s%s%s\n' "$C_GREEN" "$*" "$C_RESET"; }
msg_warn() { printf '%ssack: %s%s\n' "$E_YELLOW" "$*" "$E_RESET" >&2; }
msg_err() { printf '%ssack: %s%s\n' "$E_RED" "$*" "$E_RESET" >&2; }
die() {
  msg_err "$*"
  exit 1
}

expect_no_args() {
  local cmd=$1
  shift
  if (($# > 0)); then
    msg_err "'$cmd' doesn't take any arguments"
    return 2
  fi
}

items_word() {
  if (($1 == 1)); then REPLY=item; else REPLY=items; fi
}

SACK_DIR="${SACK_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/sack}"
# items/ holds the files, index holds their order
SACK_ITEMS_DIR="$SACK_DIR/items"
SACK_INDEX="$SACK_DIR/index"

SACK_CAPACITY="${SACK_CAPACITY:-$SACK_DEFAULT_CAPACITY}"
if [[ ! $SACK_CAPACITY =~ ^[1-9][0-9]*$ ]]; then
  msg_warn "SACK_CAPACITY must be a positive whole number (got '$SACK_CAPACITY'); using $SACK_DEFAULT_CAPACITY"
  SACK_CAPACITY=$SACK_DEFAULT_CAPACITY
fi
