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
    local table="$RUN_DIR/$CURR_DB/$table_name"
    local table_schema="$RUN_DIR/$CURR_DB/.$table_name.schema"

    if [[ ! -f "$table" || ! -f "$table_schema" ]]; then
        echo "$ERR_NOT_FILE: $table_name" >&2
        return 1
    fi

    local -a field_names
    local -a matching_lines
    local -a row

    local name type rest
    local width=20
    local border="+"
    local separator="|"

    while IFS='|' read -r name type rest; do
        field_names+=("$name")
    done < "$table_schema"

    find_matching_records "$table_name" "$2" matching_lines || return 1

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

    local line_number line value

    for line_number in "${matching_lines[@]}"; do
        line=$(sed -n "${line_number}p" "$table")

        IFS=',' read -ra row <<< "${line},__ROW_END__"
        row=("${row[@]:0:${#row[@]}-1}")

        printf '|'
        for value in "${row[@]}"; do
            printf ' %-*s |' "$width" "$value"
        done
        echo
    done

    printf '%s\n' "$border"
    echo
}