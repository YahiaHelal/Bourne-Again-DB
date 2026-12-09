#!/bin/bash


drop_db() {
  if [[ "$#" -ne 1 ]]; then 
    echo "Usage: $0 <database_name> " >&2
    return 1
  fi

  rm -rf "$RUN_DIR/$1"
  echo "DB: $1 has been deleted successfully" >&2
  CURR_DB=""
}