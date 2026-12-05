#!/bin/bash


list_tables() {
  if ! connected; then
    echo ERR_NOT_CONNECTED
    return 1
  fi
  echo "CURRENT_TABLES: "
  ls $RUN_DIR/$CURR_DB
}



