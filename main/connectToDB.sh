#!/bin/bash


connect_db() {
  if [[ -z $1 ]] || ! folder_exists "$1"; then
    echo "Database not found"
    return 1
  fi
  CURR_DB=$1
}