# shellcheck shell=bash

_sack() {
  local cur=${COMP_WORDS[COMP_CWORD]}
  local commands="add peek dump rummage shake weigh help"

  if ((COMP_CWORD == 1)); then
    mapfile -t COMPREPLY < <(compgen -W "$commands --help --version" -- "$cur")
    return 0
  fi

  if [[ ${COMP_WORDS[1]} == add ]]; then
    if declare -F _filedir >/dev/null; then
      _filedir
    else
      compopt -o filenames 2>/dev/null
      mapfile -t COMPREPLY < <(compgen -f -- "$cur")
    fi
  fi
}

complete -F _sack sack
