#!/bin/bash

list_dbs() {
  entries=$(ls "$RUN_DIR" | wc -l )
  if [[ entries -eq 0 ]]; then
    echo "No available databases at the moment" >&2
  else
    echo "CURRENT DATABASES:" >&2
    ls $RUN_DIR >&2
  fi
}