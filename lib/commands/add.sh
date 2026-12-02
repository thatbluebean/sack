# shellcheck shell=bash

# 1. check every arg, skip the bad ones
# 2. move them in one at a time
# 3. the sack bursts the moment it hits capacity and spills into the current
#    directory. args that haven't gone in yet stay where they are.

ADD_QUEUE=()

# returns 1 and sets REPLY to the reason if the path can't go in
_add_check() {
  local path=$1 name=${1##*/} q

  if [[ -L $path ]]; then
    REPLY="'$path' is a symlink; only plain files fit in the sack"
  elif [[ ! -e $path ]]; then
    if [[ $path == *[*?[]* ]]; then
      REPLY="'$path' matched nothing"
    else
      REPLY="'$path': no such file"
    fi
  elif [[ -d $path ]]; then
    REPLY="'$path' is a directory; the sack only takes files"
  elif [[ ! -f $path ]]; then
    REPLY="'$path' isn't a regular file; the sack won't take it"
  elif [[ $name == *$'\n'* ]]; then
    REPLY="'$path' has a newline in its name, which the sack can't cope with"
  elif [[ -e $SACK_ITEMS_DIR/$name || -L $SACK_ITEMS_DIR/$name ]]; then
    REPLY="the sack already has a '$name'; rename '$path' before adding it"
  else
    for q in "${ADD_QUEUE[@]}"; do
      if [[ ${q##*/} == "$name" ]]; then
        REPLY="'$path' and '$q' are both called '$name'; rename one of them"
        return 1
      fi
    done
    return 0
  fi
  return 1
}

_add_burst() {
  local left=$1 rc

  flavor_pick BURST_LINES "$SACK_CAPACITY"
  printf '%s%s%s\n' "$C_RED" "$REPLY" "$C_RESET"

  store_release_all SPILL_LINES
  rc=$?

  items_word "$RELEASED"
  msg "Spilled $RELEASED $REPLY into the current directory."
  if ((rc != 0)); then
    msg "${#SACK_ITEMS[@]} stayed behind in the sack."
  fi
  if ((left > 0)); then
    items_word "$left"
    msg_warn "$left more $REPLY didn't make it in. They're still where they were."
  fi

  ((rc == 0 && left == 0))
}

cmd_add() {
  if (($# == 0)); then
    msg_err "nothing to add. Usage: sack add <file>..."
    return 2
  fi

  store_load
  local path name i rc left=0 burst=0 rejected=0 failed=0
  ADD_QUEUE=()

  for path in "$@"; do
    if _add_check "$path"; then
      ADD_QUEUE+=("$path")
    else
      msg_warn "$REPLY"
      rejected=$((rejected + 1))
    fi
  done

  local incoming=${#ADD_QUEUE[@]}
  if ((incoming == 0)); then
    msg_err "nothing went into the sack."
    return 1
  fi

  for ((i = 0; i < incoming; i++)); do
    path=${ADD_QUEUE[i]}
    name=${path##*/}
    if mv -n -- "$path" "$SACK_ITEMS_DIR/$name"; then
      SACK_ITEMS+=("$name")
      flavor ADD_LINES "${C_BOLD}${name}${C_RESET}"
      if ((${#SACK_ITEMS[@]} >= SACK_CAPACITY)); then
        burst=1
        left=$((incoming - i - 1))
        break
      fi
    else
      msg_warn "couldn't move '$path' into the sack"
      failed=$((failed + 1))
    fi
  done

  store_save "${SACK_ITEMS[@]}"

  if ((burst)); then
    _add_burst "$left"
    rc=$?
    return $((rc != 0 || rejected + failed > 0))
  fi

  fullness_report "${#SACK_ITEMS[@]}" "$SACK_CAPACITY"
  ((rejected + failed == 0))
}
