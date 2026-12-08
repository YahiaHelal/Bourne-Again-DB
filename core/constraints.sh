#!/bin/bash


#BUG: getting empty line_number, gets only 2 args instead of 3
add_constraint() {
  if [[ "$#" -ne 3 ]]; then
    # echo "DEBUG: no args: $#" >&2
    # echo "DEBUG: no args: $1 $2 $3" >&2
    echo "Usage: $0 <line_number> <constaint> <file_name>" >&2
    return 1
  fi

  local lineNumber="$1"
  shift
  local constraint="${1,,}"
  shift
  local fileName="$1"
  shift

  echo "DEBUG: $lineNumber $constraint $fileName" >&2

  if ! is_number $lineNumber; then
    echo $ERR_NOT_NUMBER $lineNumber >&2
    return 1
  fi

  if [[ ! -f "$RUN_DIR/$CURR_DB/$fileName" ]]; then
    echo "ERR_NOT_FILE $fileName" >&2
    return 1
  fi

  local found=0
  for constr in "${CONSTRAINTS[@]}"; do
    if [[ "$constr" == $constraint ]]; then
      found=1
      sed -i "${lineNumber}s/$/|${constraint}/" "$RUN_DIR/$CURR_DB/$fileName"
      break
    fi
  done

  if [[ $found -eq 0 ]]; then
    echo "$ERR_INVALID_CONSTRAINT $constraint"
    return 1
  fi

}

# is_not_null() { 
#   #takes table_name, field_number
#   #validate filed_number in .schema table
#   #returns true if the user entry is not empty or empty string

# }

# is_uniq() {
#   #takes table_name, field_number
#   #validate field_number in .schema table
#   #returns true if the vertical count under that field number is at most 1
# }

is_primary_key() {
  if [[ "$#" -ne 2 ]]; then
    echo "Usage: $0 <field_name> <file_name>"
    return 1
  fi

  if [[ ! -f "$2" ]]; then
    echo "$ERR_NOT_FILE $2"
    return 1
  fi

  local -i count
  count=$(word_record_count "$2")

  [[ -n "$1" ]] && [[ $count -eq 0 ]]
}   


# NEXT MOVE: you can count words appearing in records now
# example:
# ahmed ahmed ahmed
# ahmed
# will return 2 since 2 ahmeds in 2 rows

# you will use this function to validate the PK

