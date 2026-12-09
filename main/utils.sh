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
  
  [[ $1 =~ [a-zA-Z] ]]
}

# pk validation
word_record_count() {
  if [[ "$#" -ne 3 ]]; then
      echo "Usage: word_record_count <word> <file_name> <field_number>" >&2
      return 1
  fi

  local word="$1"
  local file="$2"
  local field="$3"

  if [[ ! -f "$RUN_DIR/$CURR_DB/$file" ]]; then
    echo "ERR_NOT_FILE $2" >&2
    return 1
  fi

  awk -F',' -v word="$word" -v field="$field" \
    '$field == word { count++ } END { print count+0 }' "$RUN_DIR/$CURR_DB/$file"
}

grab_pk_field_number() {
  if [[ "$#" -ne 1 ]]; then
        echo "Usage: get_pk_field_number <schema_file>" >&2
        return 1
  fi

  local table_schema="$RUN_DIR/$CURR_DB/.$1.schema"

  if [[ ! -f "$table_schema" ]]; then
      echo "ERR_NOT_FILE $table_schema" >&2
      return 1
  fi

   awk -F'|' '$3 == "pk" { print NR; exit }' "$table_schema"
}

# the < <() is process substitution, feeds the oputput of cut to fields
grab_fields() {
  local -n _out=$1 #alias
  shift
  local -a fields

  mapfile -t fields < <(cut -d'|' -f1 "$RUN_DIR/$CURR_DB/.$1.schema")
  _out=("${fields[@]}")
}

grab_field_types() {
  local -n result=$1
  local table_schema="$RUN_DIR/$CURR_DB/.$2.schema"

  result=()

  while IFS='|' read -r name type constraint; do
      result+=("$type")
  done < "$table_schema"
}

grab_tables() {
  local -n result=$1
  local table_dir="$RUN_DIR/$CURR_DB"

  result=()

  while IFS= read -r -d '' file; do
      result+=("${file##*/}")
  done < <(find "$table_dir" -maxdepth 1 -type f ! -name '.*' -print0)
}


display_table_metadata() {
    local table_name="$1"
    local table_schema="$RUN_DIR/$CURR_DB/.$1.schema"

    local col_width=20
    local type_width=14
    local constraint_width=20

    # Generate border dynamically
    local border
    printf -v border '+%*s+%*s+%*s+' \
        $((col_width + 2)) "" \
        $((type_width + 2)) "" \
        $((constraint_width + 2)) ""

    border="${border// /-}"

    echo
    printf "  Table: %s\n" "$table_name"
    printf "  ==================================================\n\n"

    printf '%s\n' "$border"
    printf "| %-*s | %-*s | %-*s |\n" \
        "$col_width" "Column" \
        "$type_width" "Type" \
        "$constraint_width" "Constraint"
    printf '%s\n' "$border"

    while IFS='|' read -r name type constraint; do

        case "$type" in
            str) type="STRING" ;;
            num) type="NUMBER" ;;
        esac

        case "$constraint" in
            pk) constraint="PRIMARY KEY" ;;
            *)  constraint="-" ;;
        esac

        printf "| %-*s | %-*s | %-*s |\n" \
            "$col_width" "$name" \
            "$type_width" "$type" \
            "$constraint_width" "$constraint"

    done < "$table_schema"

    printf '%s\n' "$border"
    echo
}


trim_whitespace_array() {
  if [[ "$#" -ne 1 ]]; then
      echo "Usage: trim_array <array_name>" >&2
      return 1
  fi

  local -n arr=$1

  for i in "${!arr[@]}"; do
      arr[i]="${arr[i]#"${arr[i]%%[![:space:]]*}"}"
      arr[i]="${arr[i]%"${arr[i]##*[![:space:]]}"}"
  done
}