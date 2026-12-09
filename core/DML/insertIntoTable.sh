#!/bin/bash

# takes (table, arr of values)
# user should enter values commaa separated (csv)
# validate each value aginst it's corresponding constraint (line numebr)
# if valid insert, otherwise ignore

insert_into_table() {
  local table="$1"
  local table_schema="$RUN_DIR/$CURR_DB/.$table.schema"

  local input
  local -a values
  local -a fields_types
  local -i fields_count
  local -i pk_field_number
  local -i pk_index


  fields_count=$(wc -l < "$table_schema")
  
  pk_field_number=$(grab_pk_field_number "$table")
  
  grab_field_types fields_types "$table"
  
  
  echo
  echo "Enter records using comma-separated values."
  echo "Enter 'q' to quit."
  echo
  echo "Example: ahmed, 1"
  echo

  while true; do
      read -rp "> " input

      [[ "$input" == "q" ]] && break

      IFS=',' read -ra values <<< "$input"
      
      [[ "${#values[@]}" -ne fields_count ]] && {
        echo "Expected $fields_count fields."
        continue
      }
      
      trim_whitespace_array values

      validate_record_types values fields_types || continue

       if [[ -n "$pk_field_number" ]]; then
          pk_index=$((pk_field_number - 1))

          if (( $(word_record_count "${values[$pk_index]}" "$table" "$pk_field_number") > 0 )); then
              echo "Primary key already exists." >&2
              continue
          fi
      fi
    
      local IFS=','
      echo "${values[*]}" >> "$RUN_DIR/$CURR_DB/$table"
      
      echo "Record inserted successfully."
  done
}
