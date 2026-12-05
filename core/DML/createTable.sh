#!/bin/bash


create_table() {
  if [[ "$#" -ne 1 ]]; then
    echo "Usage: $0 <table_name> " 
    return 1
  fi

  if ! connected; then
    echo ERR_NOT_CONNECTED
    return 1
  fi

  if file_exists "$RUN_DIR/$CURR_DB/$1"; then
    echo "Table with this name already exists"
    return 1
  fi
   
  touch "$RUN_DIR/$CURR_DB/$1"
  echo "Table: $1 created successfully"
}