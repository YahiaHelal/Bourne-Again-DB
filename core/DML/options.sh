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
    echo "$ERR_NOT_CONNECTED"
    return 1
  fi

  local tableName
  read -p "Enter table name: " tableName

  if file_exists "$tableName"; then
    echo "Table with this name already exists"
    return 1
  fi
  
  create_table $tableName
}



list_tables_option() {
  if ! connected; then
    echo "$ERR_NOT_CONNECTED"
    return 1
  fi

  list_tables
}

drop_table_option() {
  if ! connected; then
    echo "$ERR_NOT_CONNECTED"
    return 1
  fi

  local tableName
  read -p "Enter table name: " tableName
  

   if ! file_exists "$tableName"; then
    echo "Table: $tableName does not exist"
    return 1
  fi

  drop_table $tableName
}

insert_into_table_option() {
  echo "executing 4"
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