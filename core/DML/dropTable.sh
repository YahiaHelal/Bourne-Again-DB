#!/bin/bash


drop_table() {
  if [[ "$#" -ne 1 ]]; then
    echo "Usage: $0 <table_name>" >&2
    return 1
  fi
  
  rm "$RUN_DIR/$CURR_DB/$1"
  rm "$RUN_DIR/$CURR_DB/.$1.schema"
  echo "Table: $1 has been deleted" >&2
}