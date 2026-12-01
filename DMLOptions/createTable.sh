#!/bin/bash


create_table() {
  if file_exists "$RUN_DIR/$CURR_DB/$1"; then
    touch $1
  else
    echo "Table with this name already exists"
}