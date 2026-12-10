#!/bin/bash



update_table_option() {
    if ! connected; then
        echo "$ERR_NOT_CONNECTED" >&2
        return 1
    fi

    local chosenTable
    local choice
    local conditions_input
    local assignments_input

    local -A conditions=()
    local -A assignments=()

    table_selection_menu chosenTable

    echo
    echo "1) Update entire table"
    echo "2) Update with conditions"
    echo

    read -rp "Choose an option: " choice

    case "$choice" in
        1)
            ;;
        2)
            echo
            echo 'Example: name="ahmed", age=32'
            read -rp "Enter conditions: " conditions_input

            parse_conditions conditions "$conditions_input" || return 1
            ;;
        *)
            echo "$ERR_BAD_OPTION $choice" >&2
            return 1
            ;;
    esac

    echo
    echo 'Enter the fields to update.'
    echo 'Example: salary=12000, department="Engineering"'
    read -rp "Assignments: " assignments_input

    parse_assignments assignments "$assignments_input" || return 1

    update_table "$chosenTable" conditions assignments
}
