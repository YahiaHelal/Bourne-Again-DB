#!/bin/bash

source vars.sh
source utils.sh
source connectToDB.sh
source ../DMLOptions/createTable.sh
source ../DDLOptions/createDB.sh
source ../DMLOptions/dropTable.sh
source ../DDLOptions/dropDB.sh
source ../DMLOptions/listTables.sh
source ../DDLOptions/listDB.sh


create_db "$1"
connect_db "$1"
create_table "$2"
list_tables 
list_dbs
list_tables
drop_db "$1"
create_table "$2"