#!/bin/bash


list_tables() {
  echo "CURRENT_TABLES: " >&2
  ls $RUN_DIR/$CURR_DB >&2
}



