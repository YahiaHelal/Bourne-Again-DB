#!/bin/bash

source ../core/DDL/connectToDB.sh
source ../core/DDL/createDB.sh
source ../core/DDL/dropDB.sh
source ../core/DDL/listDB.sh


create_db_option() {
  local dbName
  read -p "Enter db name: " dbName

   if folder_exists "$dbName"; then
    echo "Database with this name already exists"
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
    echo "DB: $dbName does not exist"
    return 1
  fi

  if ! connected_to "$dbName"; then
    echo "DB: You're not connected to DB($dbName)"
    return 1
  fi

  drop_db $dbName
}


connect_to_db_option() {
  local dbName
  read -p "Enter db name: " dbName
   if ! folder_exists "$dbName"; then
    echo "Database not found"
    return 1
  fi
  echo
  connect_db $dbName
  echo
  
  database_menu
}