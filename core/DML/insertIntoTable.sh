#!/bin/bash

insert_into_table() {
    local table="$1"
    local table_file="$RUN_DIR/$CURR_DB/$table"
    local table_schema="$RUN_DIR/$CURR_DB/.$table.schema"

    local input
    local -a values
    local -a fields_types
    local -i fields_count

    fields_count=$(wc -l < "$table_schema")

    grab_field_types fields_types "$table"

    echo
    echo "Enter records using comma-separated values."
    echo "String values must be enclosed in double quotes."
    echo "Empty fields represent NULL."
    echo "Enter 'q' to quit."
    echo
    echo 'Example: "ahmed", 1, , "developer"'
    echo

    while true; do
        read -rp "> " input

        [[ "$input" == "q" ]] && break

        parse_csv_values values "$input"

        if [[ "${#values[@]}" -ne "$fields_count" ]]; then
            echo "Expected $fields_count fields."
            continue
        fi

        trim_whitespace_array values

        validate_record_types values fields_types || continue

        validate_record_constraints values "$table" || continue

        local IFS=','
        printf '%s\n' "${values[*]}" >> "$table_file"

        echo "Record inserted successfully."
    done
}
