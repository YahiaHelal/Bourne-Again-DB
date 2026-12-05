#!/bin/bash

number() {
  if [[ "$#" -ne 1 ]]; then
    echo "number(value): got no arguments"
    return 1
  fi
  
  [[ $1 =~ ^[0-9]+$ ]]
}

str() {
  if [[ "$#" -ne 1 ]]; then
    echo "str(value): got no arguments"
    return 1
  fi 
  
  [[ $1 =~ ^[a-zA-Z]+$ ]]
}

count_per_record() {
  #TODO: the happy scenario, valudate as before
  if [[ "$#" -ne 2 ]]; then
    echo "Usage: $0 <word> <file_name>"
    return 1
  fi
  if [[ ! -f "$2" ]]; then
    echo "$0: there's not file namd $2"
    return 1
  fi
  grep -ci "$1" "$2"
}

# NEXT MOVE: you can count words appearing in records now
# example:
# ahmed ahmed ahmed
# ahmed
# will return 2 since 2 ahmeds in 2 rows

# you will use this function to validate the PK

