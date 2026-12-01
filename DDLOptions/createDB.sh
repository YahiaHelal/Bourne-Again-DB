#!/bin/bash

create_db() {
  if folder_exists "$RUN_DIR/$1"; then
    echo "Database with this name already exists"
  else
    connect $1
    echo "Success: connected to $1"
}
