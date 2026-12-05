#!/bin/bash


drop_db() {
  if [[ "$#" -ne 1 ]]; then 
    echo "Usage: $0 <database_name> "
    return 1
  fi

  if ! folder_exists "$1"; then
    echo "DB: $1 does not exist"
    return 1
  fi

  if ! connected_to "$1"; then
    echo "DB: You're not connected to DB($1)"
    return 1
  fi

  rm -rf "$RUN_DIR/$1"
  echo "DB: $1 has been deleted successfully"
  CURR_DB=""
}