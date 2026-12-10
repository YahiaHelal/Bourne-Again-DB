#!/bin/bash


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