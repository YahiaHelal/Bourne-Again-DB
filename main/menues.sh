#!/bin/bash

main_menu() {
  select _ in "${MAIN_MENU_OPTIONS[@]}"; do
    case $REPLY in
      [1-4]) "${MAIN_MENU_OPTIONS_DISPATCHER[$REPLY - 1]}" ;;
      *)      echo "$ERR_BAD_OPTION $REPLY" >&2 ;;
    esac
  done
}

database_menu() {
   select _ in "${DB_OPTIONS[@]}"; do
    case $REPLY in
      [1-7]) "${DB_OPTIONS_DISPATCHER[$REPLY - 1]}";;
      *)      echo "$ERR_BAD_OPTION $REPLY" >&2;;
    esac
  done
}

field_type_menu() {
  local -n type=$1
  shift
  local choice

  select choice in "${TYPES[@]}"; do
    case $REPLY in 
      [1-2])  type="$choice"
              break ;;
      *)      echo "$ERR_BAD_OPTION $REPLY" >&2;;
    esac
  done
}

primary_key_selection_menu() {
  local -n result=$1
  shift

  local -a tableFields=("$@")
  local choice

  select choice in "${tableFields[@]}"; do
    if [[ -n "$choice" ]]; then
      result="$REPLY"
      break
    else
      echo "$ERR_BAD_OPTION $REPLY" >&2
    fi
  done
}
