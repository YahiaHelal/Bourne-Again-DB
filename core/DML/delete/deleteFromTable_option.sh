#!/bin/bash


delete_from_table_option() {
    if ! connected; then
        echo "$ERR_NOT_CONNECTED" >&2
        return 1
    fi

    local chosenTable
    local choice
    local input

    local -A conditions=()

    table_selection_menu chosenTable

    echo
    echo "1) Delete entire table contents"
    echo "2) Delete with conditions"
    echo

    read -rp "Choose an option: " choice

    case "$choice" in
        1)
            ;;
        2)
            echo
            echo 'Example: name="ahmed", age=32'
            read -rp "Enter conditions: " input

            parse_conditions conditions "$input" || return 1
            ;;
        *)
            echo "$ERR_BAD_OPTION $choice" >&2
            return 1
            ;;
    esac

    delete_from_table "$chosenTable" conditions
}