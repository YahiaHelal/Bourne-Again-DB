#!/bin/bash

update_table() {
    if [[ "$#" -ne 3 ]]; then
        echo "Usage: update_table <table> <conditions_array> <assignments_array>" >&2
        return 1
    fi

    local table_name="$1"
    local -n conditions_ref=$2
    local -n assignments_ref=$3

    local table="$RUN_DIR/$CURR_DB/$table_name"
    local schema="$RUN_DIR/$CURR_DB/.$table_name.schema"

    if [[ ! -f "$table" || ! -f "$schema" ]]; then
        echo "$ERR_NOT_TABLE $table_name" >&2
        return 1
    fi

    if [[ "${#assignments_ref[@]}" -eq 0 ]]; then
        echo "No assignments provided." >&2
        return 1
    fi

    local -a matching_lines
    find_matching_records "$table_name" "$2" matching_lines || return 1

    if [[ "${#matching_lines[@]}" -eq 0 ]]; then
        echo "No matching records found."
        return 0
    fi

    local -A matching_set=()
    local -A field_indexes=()

    local -a field_types
    local -a row
    local name type rest
    local index=0
    local line_number

    while IFS='|' read -r name type rest; do
        field_indexes["$name"]=$index
        field_types+=("$type")
        ((index += 1))
    done < "$schema"

    for name in "${!assignments_ref[@]}"; do
        if [[ ! -v "field_indexes[$name]" ]]; then
            echo "Unknown field: $name" >&2
            return 1
        fi
    done

    for line_number in "${matching_lines[@]}"; do
        matching_set["$line_number"]=1
    done

    line_number=0

    local temp_file
    temp_file=$(mktemp "${table}.tmp.XXXXXX") || return 1

    local line value field_index
    local updated=0

    while IFS= read -r line || [[ -n "$line" ]]; do
        ((line_number += 1))

        IFS=',' read -ra row <<< "${line},__ROW_END__"
        row=("${row[@]:0:${#row[@]}-1}")

        if [[ -v "matching_set[$line_number]" ]]; then
            for name in "${!assignments_ref[@]}"; do
                field_index="${field_indexes[$name]}"
                row[field_index]="${assignments_ref[$name]}"
            done

            validate_record_types row field_types || {
                rm -f "$temp_file"
                return 1
            }

            ((updated += 1))
        fi

        local IFS=','
        printf '%s\n' "${row[*]}" >> "$temp_file"

    done < "$table"

    validate_table_file "$temp_file" "$table_name" || {
        rm -f "$temp_file"
        return 1
    }

    mv "$temp_file" "$table" || {
        rm -f "$temp_file"
        return 1
    }

    echo "$updated record(s) updated successfully."
}