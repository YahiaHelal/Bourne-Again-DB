#!/bin/bash

create_db() {
  if [[ "$#" -ne 1 ]]; then
    echo "Usage: $0 <database_name>"
    return 1

  if folder_exists "$RUN_DIR/$1"; then
    echo "Database with this name already exists"
    return 1
  fi

  mkdir -p "$RUN_DIR/$1"
  echo "DB: $1 Has been created successfully"
}
