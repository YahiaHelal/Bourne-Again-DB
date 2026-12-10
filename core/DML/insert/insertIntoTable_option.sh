#!/bin/bash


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
