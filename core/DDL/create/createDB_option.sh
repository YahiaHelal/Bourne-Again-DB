#!/bin/bash



create_db_option() {
  local dbName
  read -p "Enter db name: " dbName

   if folder_exists "$dbName"; then
    echo "Database with this name already exists" >&2
    return 1
   fi

   create_db $dbName
}