#!/bin/bash


connect_db() {
  if [[ "$#" -ne 1 ]]; then
    echo "Usage: $0 <database_name>"
    return 1
  fi

  if ! folder_exists "$1"; then
    echo "Database not found"
    return 1
  fi
  
  CURR_DB=$1
}