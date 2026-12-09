#!/bin/bash

create_db() {
  if [[ "$#" -ne 1 ]]; then
    echo "Usage: $0 <database_name>" >&2
    return 1
  fi

  mkdir -p "$RUN_DIR/$1"
  echo "DB: $1 Has been created successfully" >&2
}
