#!/bin/bash

source vars.sh
source ../DMLOptions/DMLUtils.sh
source ../DDLOptions/DDLUtils.sh
source connectToDB.sh
source ../DMLOptions/createTable.sh
source ../DDLOptions/createDB.sh
source ../DMLOptions/dropTable.sh
source ../DDLOptions/dropDB.sh
source ../DMLOptions/listTables.sh
source ../DDLOptions/listDB.sh
create_db "$1"
create_db "$2"
create_db "$3"
# drop_db $1
# connect_db "$1"
# create_table "$2"
# create_table "$3"
# list_tables 
# drop_table "$2"
list_db