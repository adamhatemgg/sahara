#!/bin/bash
while read -r last_line
do
cpu=$(echo "$last_line" | cut -d' ' -f1 | cut -d'=' -f2)
mem=$(echo "$last_line" | cut -d' ' -f2 | cut -d'=' -f2)
disk=$(echo "$last_line" | cut -d' ' -f3 | cut -d'=' -f2)
load=$(echo "$last_line" | cut -d' ' -f4 | cut -d'=' -f2)
echo "cpu: $cpu mem: $mem disk: $disk load: $load"

cpu_int=${cpu%.*}
mem_int=${mem%.*}

if [ $cpu_int -gt 80 ] 
then
  mood="tired"
elif [ $disk -gt 80 ]
then 
  mood="hungry"
elif [ $mem_int -gt 80 ]  
then
  mood="worried"
elif [ $cpu_int -lt 2 ]
then 
   mood="sleeping"
else
  mood="happy"
fi
echo "Mood: $mood"
echo "{\"cpu\": $cpu, \"memory\": $mem, \"disk\": $disk, \"load\": $load, \"mood\": \"$mood\"}" > status.json
echo "$cpu,$mem,$disk,$load" >> brain/history.csv
done
