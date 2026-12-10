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

# check the table after update ?
validate_table_file() {
    if [[ "$#" -ne 2 ]]; then
        echo "Usage: validate_table_file <data_file> <table_name>" >&2
        return 1
    fi

    local data_file="$1"
    local table_name="$2"
    local table_schema="$RUN_DIR/$CURR_DB/.$table_name.schema"

    local -a field_types
    local -a field_constraints
    local -a values

    local -A seen=()

    local -a schema_fields
    local line constraint
    local index=0
    local key

    
    while IFS='|' read -ra schema_fields; do
        field_types+=("${schema_fields[1]}")

        local constraints="|"
        for constraint in "${schema_fields[@]:2}"; do
            constraints+="$constraint|"
        done

        field_constraints+=("$constraints")
    done < "$table_schema"

    while IFS= read -r line || [[ -n "$line" ]]; do
        parse_csv_values values "$line"
        trim_whitespace_array values

        if [[ "${#values[@]}" -ne "${#field_types[@]}" ]]; then
            echo "Invalid record: incorrect number of fields." >&2
            return 1
        fi

        validate_record_types values field_types || return 1

        for ((index = 0; index < ${#values[@]}; index++)); do
            local value="${values[index]}"
            local constraints="${field_constraints[index]}"

            if [[ "$constraints" == *"|pk|"* || "$constraints" == *"|nn|"* ]]; then
                if [[ -z "$value" ]]; then
                    echo "Field $((index + 1)) cannot be NULL." >&2
                    return 1
                fi
            fi

            if [[ "$constraints" == *"|pk|"* || "$constraints" == *"|uniq|"* ]]; then
                [[ -z "$value" ]] && continue

                key="$index:$value"

                if [[ -v "seen[$key]" ]]; then
                    echo "Duplicate value '$value' in field $((index + 1))." >&2
                    return 1
                fi

                seen["$key"]=1
            fi
        done
    done < "$data_file"

    return 0
}