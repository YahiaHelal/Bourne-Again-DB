#!/bin/bash


create_table() {
  if [[ "$#" -ne 1 ]]; then
    echo "Usage: $0 <table_name> "  >&2
    return 1
  fi

  local tableName="$1"
  local baseDir="$RUN_DIR/$CURR_DB"

  touch "$baseDir/$tableName"
  touch "$baseDir/.$tableName.schema"


  local numberOfFields
  read -p "Enter number of fields you want insdie $1: " numberOfFields
  
  if ! is_number "$numberOfFields"; then
    echo "$ERR_NOT_NUMBER $numberOfFields" >&2
    return 1
  fi

  for ((i=0; i<numberOfFields; i++)); do
    local fieldName
    local fieldType
    
    read -p "Enter field name: " fieldName
    field_type_menu fieldType

    echo "$fieldName|$fieldType" >> "$baseDir/.$tableName.schema"
  
  done
  
  local -a outFields
  grab_fields outFields $tableName




}