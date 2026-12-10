#!/bin/bash

# get the user input validate and convert it to the format select_from_table expects

select_from_table_option() {
  if ! connected; then
    echo "$ERR_NOT_CONNECTED" >&2
    return 1
  fi

  local chosenTable
  local choice
  local input

  declare -A conditions=()

  table_selection_menu chosenTable

  echo
  echo "1) Select entire table"
  echo "2) Select with conditions"
  echo

  read -rp "Choose an option: " choice

  case "$choice" in
    1)
      select_from_table "$chosenTable" conditions
      ;;
    2)
      echo
      echo 'Example: name="ahmed", age=32'
      read -rp "Enter conditions: " input

      parse_conditions conditions "$input" || return 1
      select_from_table "$chosenTable" conditions
      ;;
    *)
      echo "$ERR_BAD_OPTION $choice" >&2
      return 1
      ;;
  esac
}

