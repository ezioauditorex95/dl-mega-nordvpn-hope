#!/bin/bash

#for i in {1..100}; do
#  echo -ne "\rProgress: $i%"
#  sleep 0.05
#done
#echo

get_dl_current_total() {
  local summary="$1"
  local total

  total=$(awk 'NR==2 {print $4, $5}' <<< "$summary")

  # print: size val unit
  echo "$total ${total%% *} ${total##* }"
}


echo "*** MEGA Download Progress ***"
INIT_SUMMARY=$(mega-transfers --summary 2>&1)
#INIT_TOTAL_DL_SIZE=$(echo "$INIT_SUMMARY" | awk 'NR==2 {print $4, $5}')
#INIT_TOTAL_DL_SIZE_VAL=${INIT_TOTAL_DL_SIZE%% *}
#INIT_TOTAL_DL_SIZE_UNIT=${INIT_TOTAL_DL_SIZE##* }
#get_dl_current_total "$INIT_SUMMARY"
#read INIT_TOTAL_DL_SIZE INIT_TOTAL_DL_SIZE_VAL INIT_TOTAL_DL_SIZE_UNIT < <(get_dl_current_total "$INIT_SUMMARY")
#echo "$INIT_TOTAL_DL_SIZE $INIT_TOTAL_DL_SIZE_VAL $INIT_TOTAL_DL_SIZE_UNIT"

while true; do
    # Get full transfer list
    TRANSFERS=$(mega-transfers --limit=2 2>&1)

    # Get summary
    SUMMARY=$(mega-transfers --summary 2>&1)
    REMAINING_DL_SIZE=$(echo "$SUMMARY" | awk 'NR==2 {print $4, $5}')
    REMAINING_DL_SIZE_VAL=${REMAINING_DL_SIZE%% *}
    REMAINING_DL_SIZE_UNIT=${REMAINING_DL_SIZE##* }



    RATE=$(vnstat --oneline | awk -F';' '{print $7}')

    printf "\r%s" "Remaining Download size : $REMAINING_DL_SIZE | Download Speed : $RATE   "
    sleep 0.1
done


