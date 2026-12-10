#!/bin/bash

source ../core/DML/createTable.sh
source ../core/DML/dropTable.sh
source ../core/DML/listTables.sh
source ../core/DML/insertIntoTable.sh
source ../core/DML/deleteFromTable.sh
source ../core/DML/selectFromTable.sh
source ../core/DML/updateTable.sh

create_table_option() {
  if ! connected; then
    echo "$ERR_NOT_CONNECTED" >&2
    return 1
  fi

  local tableName
  read -p "Enter table name: " tableName

  if file_exists "$tableName"; then
    echo "Table with this name already exists" >&2
    return 1
  fi
  
  echo >&2
  create_table $tableName
  echo >&2
}



list_tables_option() {
  if ! connected; then
    echo "$ERR_NOT_CONNECTED" >&2
    return 1
  fi
  echo >&2
  list_tables
  echo >&2
}

drop_table_option() {
  if ! connected; then
    echo "$ERR_NOT_CONNECTED" >&2
    return 1
  fi

  local tableName
  read -p "Enter table name: " tableName
  

   if ! file_exists "$tableName"; then
    echo "Table: $tableName does not exist" >&2
    return 1
  fi

  echo >&2
  drop_table $tableName
  echo >&2
}

insert_into_table_option() {
  if ! connected; then
    echo "$ERR_NOT_CONNECTED" >&2
    return 1
  fi

  local chosenTable
  table_selection_menu chosenTable
  
  display_table_metadata "$chosenTable"

  insert_into_table "$chosenTable"
}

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


delete_from_table_option() {
    if ! connected; then
        echo "$ERR_NOT_CONNECTED" >&2
        return 1
    fi

    local chosenTable
    local choice
    local input

    local -A conditions=()

    table_selection_menu chosenTable

    echo
    echo "1) Delete entire table contents"
    echo "2) Delete with conditions"
    echo

    read -rp "Choose an option: " choice

    case "$choice" in
        1)
            ;;
        2)
            echo
            echo 'Example: name="ahmed", age=32'
            read -rp "Enter conditions: " input

            parse_conditions conditions "$input" || return 1
            ;;
        *)
            echo "$ERR_BAD_OPTION $choice" >&2
            return 1
            ;;
    esac

    delete_from_table "$chosenTable" conditions
}


update_table_option() {
    if ! connected; then
        echo "$ERR_NOT_CONNECTED" >&2
        return 1
    fi

    local chosenTable
    local choice
    local conditions_input
    local assignments_input

    local -A conditions=()
    local -A assignments=()

    table_selection_menu chosenTable

    echo
    echo "1) Update entire table"
    echo "2) Update with conditions"
    echo

    read -rp "Choose an option: " choice

    case "$choice" in
        1)
            ;;
        2)
            echo
            echo 'Example: name="ahmed", age=32'
            read -rp "Enter conditions: " conditions_input

            parse_conditions conditions "$conditions_input" || return 1
            ;;
        *)
            echo "$ERR_BAD_OPTION $choice" >&2
            return 1
            ;;
    esac

    echo
    echo 'Enter the fields to update.'
    echo 'Example: salary=12000, department="Engineering"'
    read -rp "Assignments: " assignments_input

    parse_assignments assignments "$assignments_input" || return 1

    update_table "$chosenTable" conditions assignments
}

back_to_main_menu() {
  main_menu
}