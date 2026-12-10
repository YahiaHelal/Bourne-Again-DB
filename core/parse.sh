#!/bin/bash

parse_key_value_pairs() {
    if [[ "$#" -ne 3 ]]; then
        echo "Usage: parse_key_value_pairs <result_array> <input> <mode>" >&2
        return 1
    fi

    local -n result=$1
    local input="$2"
    local mode="$3"

    if [[ "$mode" != "condition" && "$mode" != "assignment" ]]; then
        echo "Invalid parsing mode: $mode" >&2
        return 1
    fi

    local -a pairs
    local pair field value

    result=()

    IFS=',' read -ra pairs <<< "$input"

    for pair in "${pairs[@]}"; do
        pair="${pair#"${pair%%[![:space:]]*}"}"
        pair="${pair%"${pair##*[![:space:]]}"}"

        if [[ "$pair" != *=* ]]; then
            echo "Invalid $mode: $pair" >&2
            return 1
        fi

        field="${pair%%=*}"
        value="${pair#*=}"

        field="${field%"${field##*[![:space:]]}"}"
        value="${value#"${value%%[![:space:]]*}"}"
        value="${value%"${value##*[![:space:]]}"}"

        if [[ -z "$field" ]]; then
            echo "Empty field name in $mode." >&2
            return 1
        fi

        if [[ "$value" == \"* || "${value: -1}" == '"' ]]; then
            if [[ ${#value} -lt 2 || "${value:0:1}" != '"' || "${value: -1}" != '"' ]]; then
                echo "Invalid string value: $value" >&2
                return 1
            fi

            if [[ "$mode" == "condition" ]]; then
                value="${value:1:${#value}-2}"
            fi
        fi

        if [[ -v "result[$field]" ]]; then
            echo "Duplicate field: $field" >&2
            return 1
        fi

        result["$field"]="$value"
    done
}

# Improvement: commas inside quoted strings are not yet unsupported
parse_conditions() {
    parse_key_value_pairs "$1" "$2" "condition"
}

parse_assignments() {
    parse_key_value_pairs "$1" "$2" "assignment"
}
