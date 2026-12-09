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


  local line
  local -a selected_fields

  primary_key_selection_menu line "${outFields[@]}"

  if ! add_constraint "$line" "pk" "$tableName"; then
      rm -f "$baseDir/$tableName" "$baseDir/.$tableName.schema"
      return 1
  fi


  constraint_selection_menu selected_fields "uniq" "${outFields[@]}"

  for line in "${selected_fields[@]}"; do
      add_constraint "$line" "uniq" "$tableName" || return 1
  done

  constraint_selection_menu selected_fields "nn" "${outFields[@]}"

  for line in "${selected_fields[@]}"; do
      add_constraint "$line" "nn" "$tableName" || return 1
  done

  echo "Table: $tableName created successfully" >&2
}