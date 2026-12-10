#!/bin/bash

# simply options
# select *
# select with where
# pk=1, name="ahmed" AND only

# takes table and array of value conditions

select_from_table() {
    if [[ "$#" -ne 2 ]]; then
        echo "Usage: select_from_table <table> <conditions_array>" >&2
        return 1
    fi

    local table_name="$1"
    local -n conditions_ref=$2

    local table="$RUN_DIR/$CURR_DB/$table_name"
    local table_schema="$RUN_DIR/$CURR_DB/.$table_name.schema"

    if [[ ! -f "$table" || ! -f "$table_schema" ]]; then
        echo "Table not found: $table_name" >&2
        return 1
    fi

    local -a field_names
    local -a row
    local -A field_indexes

    local name type
    local index=0

    while IFS='|' read -r name type rest; do
        field_names+=("$name")
        field_indexes["$name"]=$index
        ((index++))
    done < "$table_schema"

    for name in "${!conditions_ref[@]}"; do
        if [[ ! -v "field_indexes[$name]" ]]; then
            echo "Unknown field: $name" >&2
            return 1
        fi
    done

    local width=20
    local border="+"
    local separator="|"

    for name in "${field_names[@]}"; do
        printf -v border '%s%*s+' "$border" "$((width + 2))" ""
        border="${border// /-}"
        separator+=" $(printf "%-${width}s" "$name") |"
    done

    echo
    echo "Table: $table_name"
    echo
    printf '%s\n' "$border"
    printf '%s\n' "$separator"
    printf '%s\n' "$border"

    local line value expected field_index
    local matches

    while IFS= read -r line; do

        IFS=',' read -ra row <<< "${line},__ROW_END__"
        row=("${row[@]:0:${#row[@]}-1}")

        matches=1

        for name in "${!conditions_ref[@]}"; do
            field_index="${field_indexes[$name]}"

            value="${row[field_index]}"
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
            printf '|'
            for value in "${row[@]}"; do
                printf ' %-*s |' "$width" "$value"
            done
            echo
        fi

    done < "$table"

    printf '%s\n' "$border"
    echo
}