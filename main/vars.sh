#!/bin/bash

RUN_DIR=../BADB
CURR_DB=""
PS3="Choose>  "
BAD_OPTION="INVALID OPTION: "

# declare -p MENU_OPTIONS OPTIONS_DISPATCHER

MENU_OPTIONS=(
              "Create Table"
              "List Tables"
              "Drop Table"
              "Insert Into Table"
              "Select From Table"
              "Delete From Table"
              "Update Table"
)
OPTIONS_DISPATCHER=(
                    "create_table_option"
                    "list_tables_option"
                    "drop_table_option"
                    "insert_into_table_option"
                    "select_from_table_option"
                    "delete_from_table_option"
                    "delete_table_option"
)