#!/bin/bash

RUN_DIR=../BADB
CURR_DB=""
PS3="Choose>  "
ERR_BAD_OPTION="INVALID OPTION: "
ERR_NOT_CONNECTED=ERR_NOT_CONNECTED

# declare -p MENU_OPTIONS OPTIONS_DISPATCHER

MAIN_MENU_OPTIONS=(
              "Create Database"
              "List Databases"
              "Connect to Database"
              "Drop Database"
)

MAIN_MENU_OPTIONS_DISPATCHER=(
                    "create_db_option"
                    "list_databases_option"
                    "connect_to_db_option"
                    "drop_database_option"
)

DB_OPTIONS=(           
              "Create Table"
              "List Tables"
              "Drop Table"
              "Insert Into Table"
              "Select From Table"
              "Delete From Table"
              "Update Table"
)
DB_OPTIONS_DISPATCHER=(
                    "create_table_option"
                    "list_tables_option"
                    "drop_table_option"
                    "insert_into_table_option"
                    "select_from_table_option"
                    "delete_from_table_option"
                    "delete_table_option"
)
