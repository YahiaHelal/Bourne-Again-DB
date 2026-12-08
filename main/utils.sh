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

is_number() {
  echo "DEBUG: $1"
  if [[ "$#" -ne 1 ]]; then
    echo "number(value): got no arguments"
    return 1
  fi
  
  [[ "$1" =~ ^[0-9]+$ ]]
}

is_string() {
  if [[ "$#" -ne 1 ]]; then
    echo "str(value): got no arguments"
    return 1
  fi 
  
  [[ $1 =~ ^[a-zA-Z]+$ ]]
}

word_record_count() {
  if [[ "$#" -ne 2 ]]; then
    echo "Usage: $0 <word> <file_name>"
    return 1
  fi
  if [[ ! -f "$2" ]]; then
    echo "ERR_NOT_FILE $2"
    return 1
  fi
  grep -ci "$1" "$2"
}


# the < <() is process substitution, feeds the oputput of cut to fields
grab_fields() {
  local -n _out=$1 #alias
  shift
  local -a fields

  mapfile -t fields < <(cut -d'|' -f1 "$RUN_DIR/$CURR_DB/.$1.schema")
  _out=("${fields[@]}")
}

