#!/bin/bash

main_menu() {

select _ in "${MENU_OPTIONS[@]}"; do
  case $REPLY in
    [1-7]) "${OPTIONS_DISPATCHER[$REPLY - 1]}" ;;
    *)      echo $BAD_OPTION $REPLY ;;
  esac
done

}

