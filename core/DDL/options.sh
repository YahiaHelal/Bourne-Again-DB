#!/bin/bash

source ../core/DDL/connectToDB.sh
source ../core/DDL/createDB.sh
source ../core/DDL/dropDB.sh
source ../core/DDL/listDB.sh


create_db_option() {
  local dbName
  read -p "Enter db name: " dbName

   if folder_exists "$dbName"; then
    echo "Database with this name already exists" >&2
    return 1
   fi

   create_db $dbName
}

list_databases_option() {
  list_dbs
}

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