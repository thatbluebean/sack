# shellcheck shell=bash
# shellcheck disable=SC2034

# {1}, {2}... are replaced by the extra args.

ADD_LINES=(
  "Stuffed {1} into the sack."
  "{1} has been swallowed by the sack."
  "Into the sack goes {1}."
  "{1} is now sack property."
  "{1} is the sack's now."
  "Pocketed {1}."
)

DUMP_LINES=(
  "Out pops {1}."
  "Burrp, {1} spews out."
  "{1} is free again."
  "Somehow {1} returned"
)

RUMMAGE_LINES=(
  "You rummage around and pull out... {1}!"
  "Your hand closes around {1}."
  "You fish out {1}."
  "Here's {1}."
)

SHAKE_LINES=(
  "You shake the sack vigorously."
  "Everything's been rearranged."
  "You give the sack a good shake."
  "Nobody knows what's on top now."
)

PEEK_LINES=(
  "You peer into the sack..."
  "You open the sack a crack..."
  "Peeking into the sack..."
)

# {1} capacity
BURST_LINES=(
  "Item {1} was one item too many! The sack explodes."
  "BANG! {1} can NOT fit, the sack bursts."
  "Oh no. All {1} items go everywhere."
  "Item number {1} was the last straw. Its over now."
)

SPILL_LINES=(
  "{1} goes flying."
  "{1} bounces across the floor."
  "{1} tumbles out."
  "{1} escapes!"
  "{1} rolls away."
)

EMPTY_QUIPS=(
  "The sack is empty. Just air in there."
  "Not a single thing in the sack. Suspicious."
)

LIGHT_QUIPS=(
  "Plenty of room left."
  "Light as a feather."
  "The sack barely notices."
)

MEDIUM_QUIPS=(
  "Getting a bit heavy."
  "Respectable heft."
  "The sack is starting to bulge."
)

HEAVY_QUIPS=(
  "Straining at the seams!"
  "The stitching is making worrying noises."
  "Careful, it's nearly full."
)

FULL_QUIPS=(
  "One more and it bursts!"
  "Packed to the brim. Do not sneeze."
  "One item from bursting, be careful now."
)

# result goes in REPLY, not stdout. a subshell would reseed RANDOM.
flavor_pick() {
  local -n _pool=$1
  shift
  local tpl=${_pool[RANDOM % ${#_pool[@]}]} i=1 a
  for a in "$@"; do
    tpl=${tpl//"{$i}"/"$a"}
    i=$((i + 1))
  done
  REPLY=$tpl
}

flavor() {
  flavor_pick "$@"
  printf '%s\n' "$REPLY"
}

fullness_report() {
  local count=$1 cap=$2 pct color pool_name
  pct=$((count * 100 / cap))

  if ((count == 0)); then
    color=$C_DIM pool_name=EMPTY_QUIPS
  elif ((count >= cap - 1)); then
    color=$C_RED pool_name=FULL_QUIPS
  elif ((pct <= 33)); then
    color=$C_GREEN pool_name=LIGHT_QUIPS
  elif ((pct <= 66)); then
    color=$C_CYAN pool_name=MEDIUM_QUIPS
  else
    color=$C_YELLOW pool_name=HEAVY_QUIPS
  fi

  local -n pool=$pool_name
  printf '%s[%d/%d]%s %s\n' "$color" "$count" "$cap" "$C_RESET" \
    "${pool[RANDOM % ${#pool[@]}]}"
}
