#!/bin/bash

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

