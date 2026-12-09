#!/bin/bash

validate_record_types() {
    local -n data_ref=$1
    local -n types_ref=$2

    for i in "${!data_ref[@]}"; do
        [[ -z "${data_ref[i]}" ]] && continue
        
        local type="${types_ref[i]}"
        local type_index=-1

        for j in "${!TYPES[@]}"; do
            if [[ "${TYPES[j]}" == "$type" ]]; then
                type_index=$j
                break
            fi
        done

        if [[ "$type_index" -eq -1 ]]; then
            echo "Unknown type: $type" >&2
            return 1
        fi

        local validator="${VALIDATE_TYPES[type_index]}"

        if ! "$validator" "${data_ref[i]}"; then
            echo "Invalid value '${data_ref[i]}' at field $((i + 1)). Expected: $type"
            return 1
        fi
    done

    return 0
}


validate_record_constraints() {
    local -n data_ref=$1
    local table="$2"
    local table_schema="$RUN_DIR/$CURR_DB/.$table.schema"

    local -a schema_fields
    local value constraint
    local -i index=0
    local -i required unique count

    while IFS='|' read -ra schema_fields; do

        value="${data_ref[index]}"
        required=0
        unique=0

        for ((j=2; j<${#schema_fields[@]}; j++)); do
            constraint="${schema_fields[j]}"

            case "$constraint" in
                pk)
                    required=1
                    unique=1
                    ;;
                nn)
                    required=1
                    ;;
                uniq)
                    unique=1
                    ;;
            esac
        done

        if [[ -z "$value" && "$required" -eq 1 ]]; then
            echo "Field '${schema_fields[0]}' cannot be NULL." >&2
            return 1
        fi

        if [[ -n "$value" && "$unique" -eq 1 ]]; then
            count=$(word_record_count "$value" "$table" "$((index + 1))") || return 1

            if (( count > 0 )); then
                echo "Duplicate value '$value' in field '${schema_fields[0]}'." >&2
                return 1
            fi
        fi

        ((index++))

    done < "$table_schema"

    return 0
}