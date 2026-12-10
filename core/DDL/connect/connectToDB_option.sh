#!/bin/bash


# TODO: menu of the current databases
connect_to_db_option() {
  local dbName
  read -p "Enter db name: " dbName
   if ! folder_exists "$dbName"; then
    echo "Database not found" >&2
    return 1
  fi
  
  echo >&2
  connect_db $dbName
  echo >&2
  
  database_menu
}