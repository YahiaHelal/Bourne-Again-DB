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

  local choosenTable
  table_selection_menu choosenTable
  
  display_table_metadata "$choosenTable"

  insert_into_table "$choosenTable"
}

select_from_table_option() {
  echo "executing 5"
}

delete_from_table_option() {
  echo "executing 6"
}

delete_table_option() {
  echo "executing 7"
}

back_to_main_menu() {
  main_menu
}