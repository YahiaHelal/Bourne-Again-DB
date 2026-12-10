#!/bin/bash

source ../core/DML/create/createTable.sh
source ../core/DML/create/createTable_option.sh

source ../core/DML/drop/dropTable.sh
source ../core/DML/drop/dropTable_option.sh

source ../core/DML/list/listTables.sh
source ../core/DML/list/listTables_option.sh

source ../core/DML/insert/insertIntoTable.sh
source ../core/DML/insert/insertIntoTable_option.sh

source ../core/DML/delete/deleteFromTable.sh
source ../core/DML/delete/deleteFromTable_option.sh


source ../core/DML/select/selectFromTable.sh
source ../core/DML/select/selectFromTable_option.sh

source ../core/DML/update/updateTable.sh
source ../core/DML/update/updateTable_option.sh





back_to_main_menu() {
  main_menu
}