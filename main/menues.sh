#!/bin/bash

main_menu() {
  select _ in "${MAIN_MENU_OPTIONS[@]}"; do
    case $REPLY in
      [1-4]) "${MAIN_MENU_OPTIONS_DISPATCHER[$REPLY - 1]}" ;;
      *)      echo $ERR_BAD_OPTION $REPLY ;;
    esac
  done
}

database_menu() {
   select _ in "${DB_OPTIONS[@]}"; do
    case $REPLY in
      [1-7]) "${DB_OPTIONS_DISPATCHER[$REPLY - 1]}" ;;
      *)      echo $ERR_BAD_OPTION $REPLY ;;
    esac
  done
}

# table_filling_menu() {
#   local tableName=""
#   local -i numberOfFields=0
#   read -p "Enter table name: " $tableName
#   read -p "Enter number of fields you want to include: " $numberOfFields

#   for ((i=0; i < numberOfFields; i++)); do
#     # read pairs field name and field type
#     local fName
#     local fType
#     local isPk

#     read -p "Enter field name: " $fName
#     read -p "Enter field type (num, str): " $fType
#     read -p "Is this field the primary key?: (y/n)" $isPk

#     if isPk; then
#       echo fName "|" fType "|" "PK" >> "$CURR_DB/$CURR_TABLE".schema
#     else
#       echo fName "|" fType >> "$CURR_DB/$CURR_TABLE".schema
#     fi
#   done
# }

