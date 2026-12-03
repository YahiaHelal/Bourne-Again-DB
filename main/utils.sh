#!/bin/bash

file_exists() { 
  [[ -f "$RUN_DIR/$CURR_DB/$1" ]]; 
}

folder_exists() { 
  [[ -d "$RUN_DIR/$1" ]]; 
}

connected() {
  [[ $CURR_DB != "" ]]
}

connected_to() {
  [[ $CURR_DB == "$1" ]]
}

