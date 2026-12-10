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
      echo "str(value): expected 1 argument" >&2
      return 1
  fi

  [[ ${#1} -ge 2 && ${1:0:1} == '"' && ${1: -1} == '"' ]]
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
    local constraint_width=30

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

    while IFS='|' read -ra fields; do
        name="${fields[0]}"
        type="${fields[1]}"
        constraints=("${fields[@]:2}")
        
        case "$type" in
            str) type="STRING" ;;
            num) type="NUMBER" ;;
        esac

        local formatted_constraints=""

        if ((${#constraints[@]})); then
            for constraint in "${constraints[@]}"; do
                case "$constraint" in
                    pk)   constraint="PRIMARY KEY" ;;
                    uniq) constraint="UNIQUE" ;;
                    nn)   constraint="NOT NULL" ;;
                esac

                [[ -n "$formatted_constraints" ]] && formatted_constraints+=", "
                formatted_constraints+="$constraint"
            done
        else
            formatted_constraints="-"
        fi

        printf "| %-*s | %-*s | %-*s |\n" \
            "$col_width" "$name" \
            "$type_width" "$type" \
            "$constraint_width" "$formatted_constraints"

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

parse_csv_values() {
    local -n result=$1
    local input="$2"
    local -a parsed

    IFS=',' read -ra parsed <<< "${input},__CSV_END__"

    result=("${parsed[@]:0:${#parsed[@]}-1}")
}


# Improvement: commas inside quoted strings are not yet unsupported,
parse_conditions() {
    if [[ "$#" -ne 2 ]]; then
        echo "Usage: parse_conditions <result_array> <input>" >&2
        return 1
    fi

    local -n result=$1
    local input="$2"

    local -a pairs
    local pair field value

    result=()

    IFS=',' read -ra pairs <<< "$input"

    for pair in "${pairs[@]}"; do
        pair="${pair#"${pair%%[![:space:]]*}"}"
        pair="${pair%"${pair##*[![:space:]]}"}"

        if [[ "$pair" != *=* ]]; then
            echo "Invalid condition: $pair" >&2
            return 1
        fi

        field="${pair%%=*}"
        value="${pair#*=}"

        field="${field%"${field##*[![:space:]]}"}"
        value="${value#"${value%%[![:space:]]*}"}"
        value="${value%"${value##*[![:space:]]}"}"

        if [[ -z "$field" ]]; then
            echo "Empty field name in condition." >&2
            return 1
        fi

        if [[ "$value" == \"*\" ]]; then
            value="${value:1:${#value}-2}"
        fi

        if [[ -v "result[$field]" ]]; then
            echo "Duplicate condition for field: $field" >&2
            return 1
        fi

        result["$field"]="$value"
    done
}

parse_assignments() {
    if [[ "$#" -ne 2 ]]; then
        echo "Usage: parse_assignments <result_array> <input>" >&2
        return 1
    fi

    local -n result=$1
    local input="$2"

    local -a pairs
    local pair field value

    result=()

    IFS=',' read -ra pairs <<< "$input"

    for pair in "${pairs[@]}"; do
        pair="${pair#"${pair%%[![:space:]]*}"}"
        pair="${pair%"${pair##*[![:space:]]}"}"

        if [[ "$pair" != *=* ]]; then
            echo "Invalid assignment: $pair" >&2
            return 1
        fi

        field="${pair%%=*}"
        value="${pair#*=}"

        field="${field%"${field##*[![:space:]]}"}"
        value="${value#"${value%%[![:space:]]*}"}"
        value="${value%"${value##*[![:space:]]}"}"

        if [[ -z "$field" ]]; then
            echo "Empty field name in assignment." >&2
            return 1
        fi

        if [[ "$value" == \"* && ( ${#value} -lt 2 || "${value: -1}" != '"' ) ]]; then
            echo "Invalid string value: $value" >&2
            return 1
        fi

        if [[ "$value" != \"* && "${value: -1}" == '"' ]]; then
            echo "Invalid string value: $value" >&2
            return 1
        fi

        if [[ -v "result[$field]" ]]; then
            echo "Duplicate assignment for field: $field" >&2
            return 1
        fi

        result["$field"]="$value"
    done
}

find_matching_records() {
    if [[ "$#" -ne 3 ]]; then
        echo "Usage: find_matching_records <table> <conditions_array> <result_array>" >&2
        return 1
    fi

    local table_name="$1"
    local -n conditions_ref=$2
    local -n result_ref=$3

    local table="$RUN_DIR/$CURR_DB/$table_name"
    local table_schema="$RUN_DIR/$CURR_DB/.$table_name.schema"

    result_ref=()

    if [[ ! -f "$table" || ! -f "$table_schema" ]]; then
        echo "$ERR_NOT_FILE $table_name" >&2
        return 1
    fi

    local -A field_indexes=()
    local name type rest
    local index=0

    while IFS='|' read -r name type rest; do
        field_indexes["$name"]=$index
        ((index += 1))
    done < "$table_schema"

    for name in "${!conditions_ref[@]}"; do
        if [[ ! -v "field_indexes[$name]" ]]; then
            echo "Unknown field: $name" >&2
            return 1
        fi
    done

    local line
    local line_number=0
    local value expected field_index
    local matches
    local -a row

    while IFS= read -r line || [[ -n "$line" ]]; do
        ((line_number += 1))

        IFS=',' read -ra row <<< "${line},__ROW_END__"
        row=("${row[@]:0:${#row[@]}-1}")

        matches=1

        for name in "${!conditions_ref[@]}"; do
            field_index="${field_indexes[$name]}"

            value="${row[field_index]-}"
            expected="${conditions_ref[$name]}"

            if [[ "$value" == \"*\" ]]; then
                value="${value:1:${#value}-2}"
            fi

            if [[ "$value" != "$expected" ]]; then
                matches=0
                break
            fi
        done

        if (( matches )); then
            result_ref+=("$line_number")
        fi

    done < "$table"

    return 0
}