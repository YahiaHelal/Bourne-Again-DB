#!/bin/bash


connect_db() {
  if [[ "$#" -ne 1 ]]; then
    echo "$#"
    echo "Usage: $0 <database_name>"
    return 1
  fi
  
  CURR_DB="$1"
  echo "Current DB: $CURR_DB"  
}