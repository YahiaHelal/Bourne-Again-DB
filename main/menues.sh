#!/bin/bash

main_menu() {
  while true; do
    select _ in "${MAIN_MENU_OPTIONS[@]}"; do
      case $REPLY in
        [1-4]) "${MAIN_MENU_OPTIONS_DISPATCHER[$REPLY - 1]}" ;;
        5)     return 0 ;;
        *)     echo "$ERR_BAD_OPTION $REPLY" >&2 ;;
      esac

      break
    done
  done
}

database_menu() {
  while true; do
    select _ in "${DB_OPTIONS[@]}"; do
      case $REPLY in
        [1-7]) "${DB_OPTIONS_DISPATCHER[$REPLY - 1]}" ;;
        8)     return 0 ;;
        *)     echo "$ERR_BAD_OPTION $REPLY" >&2 ;;
      esac

      break
    done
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
  echo
  echo "Please select the primary key field" >&2
  echo
  select choice in "${tableFields[@]}"; do
    if [[ -n "$choice" ]]; then
      result="$REPLY"
      break
    else
      echo "$ERR_BAD_OPTION $REPLY" >&2
    fi
  done
}


table_selection_menu() {
  declare -a tables
  grab_tables tables
  
  local -n choice="$1"
  select table in "${tables[@]}"; do
    if [[ -n "$table" ]]; then
      choice="$table"
      break
    else
      echo "$ERR_BAD_OPTION $REPLY" >&2
    fi
  done
}

constraint_selection_menu() {
    local -n result=$1
    local constraint="$2"
    shift 2

    local -a tableFields=("$@")
    local -a selections
    local input field valid

    result=()

    echo
    echo "Select fields for the '$constraint' constraint:"
    echo

    for i in "${!tableFields[@]}"; do
        printf "  %d) %s\n" "$((i + 1))" "${tableFields[i]}"
    done

    echo

    while true; do
        read -rp "Enter comma-separated field numbers (or Enter to skip): " input

        [[ -z "$input" ]] && return 0

        IFS=',' read -ra selections <<< "$input"
        trim_whitespace_array selections

        valid=1

        for field in "${selections[@]}"; do
            if ! is_number "$field" || 
                (( field < 1 || field > ${#tableFields[@]} )); then
                echo "$ERR_BAD_OPTION: $field" >&2
                valid=0
                break
            fi
        done

        if (( valid )); then
            result=("${selections[@]}")
            return 0
        fi

        echo "Please try again."
    done
}