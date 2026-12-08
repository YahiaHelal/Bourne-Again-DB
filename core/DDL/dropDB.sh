#!/bin/bash


drop_db() {
  if [[ "$#" -ne 1 ]]; then 
    echo "Usage: $0 <database_name> "
    return 1
  fi

  rm -rf "$RUN_DIR/$1"
  echo "DB: $1 has been deleted successfully"
  CURR_DB=""
}