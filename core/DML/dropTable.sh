#!/bin/bash


drop_table() {
  if [[ "$#" -ne 1 ]]; then
    echo "Usage: $0 <table_name>" 
    return 1
  fi

  if ! connected; then
    echo ERR_NOT_CONNECTED
    exit 1
  fi

  if ! file_exists "$1"; then
    echo "Table: $1 does not exist"
    return 1
  fi
  
  rm $RUN_DIR/$CURR_DB/$1
  echo "Table: $1 has been deleted"
}