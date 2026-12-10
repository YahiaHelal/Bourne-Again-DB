#!/bin/bash

# basically 2 options
# delete the entire table data
# delete lines where
# pk = 1, name="yahia" AND only


delete_from_table() {
    if [[ "$#" -ne 2 ]]; then
        echo "Usage: delete_from_table <table> <conditions_array>" >&2
        return 1
    fi

    local table_name="$1"
    local -n conditions_ref=$2

    local table="$RUN_DIR/$CURR_DB/$table_name"
    local table_scehma="$RUN_DIR/$CURR_DB/.$table_name.schema"

    if [[ ! -f "$table" || ! -f "$table_scehma" ]]; then
        echo "$ERR_NOT_FILE $table_name" >&2
        return 1
    fi

    local -a matching_lines
    find_matching_records "$table_name" "$2" matching_lines || return 1

    if [[ "${#matching_lines[@]}" -eq 0 ]]; then
        echo "No matching records found."
        return 0
    fi

    local temp_file
    temp_file=$(mktemp "${table}.tmp.XXXXXX") || return 1

    local line_numbers="${matching_lines[*]}"

    awk -v lines="$line_numbers" '
        BEGIN {
            count = split(lines, numbers, " ")
            for (i = 1; i <= count; i++)
                remove[numbers[i]] = 1
        }

        !(NR in remove)
    ' "$table" > "$temp_file" || {
        rm -f "$temp_file"
        return 1
    }

    mv "$temp_file" "$table" || {
        rm -f "$temp_file"
        return 1
    }

    echo "${#matching_lines[@]} record(s) deleted successfully."
}