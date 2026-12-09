#!/bin/bash

RUN_DIR=../BADB
CURR_DB=""
PS3="Choose>  "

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
              "Back"
)
DB_OPTIONS_DISPATCHER=(
                    "create_table_option"
                    "list_tables_option"
                    "drop_table_option"
                    "insert_into_table_option"
                    "select_from_table_option"
                    "delete_from_table_option"
                    "delete_table_option"
                    "back_to_main_menu"
)


TYPES=(
  "str"
  "num"
)

VALIDATE_TYPES=(
  "is_string"
  "is_number"
)

CONSTRAINTS=(
  "pk"
  "uniq"
  "nn"
)

VALIDATE_CONSTRAINTS=(
  "is_pk"
  "is_uniq"
  "is_not_null"
)


ERR_BAD_OPTION="INVALID OPTION: "
ERR_INVALID_CONSTRAINT="Invalid Constraint: "
ERR_NOT_CONNECTED="You're not connected to any database"
ERR_NOT_NUMBER="Expected: number got: string: "
ERR_NOT_STR="Expected: string got: number: "
ERR_NOT_UNIQ="Can't have more than one of this field: "
ERR_NOT_FILE="There is no file named: "
