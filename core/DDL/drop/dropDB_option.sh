#!/bin/bash



drop_database_option() {
  local dbName
  read -p "Enter db name: " dbName

  if ! folder_exists "$dbName"; then
    echo "DB: $dbName does not exist" >&2
    return 1
  fi

  if ! connected_to "$dbName"; then
    echo "DB: You're not connected to DB($dbName)" >&2
    return 1
  fi

  drop_db $dbName
}