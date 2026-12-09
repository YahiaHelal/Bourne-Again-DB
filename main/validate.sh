#!/bin/bash

validate_record_types() {
    local -n data_ref=$1
    local -n types_ref=$2

    for i in "${!data_ref[@]}"; do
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
