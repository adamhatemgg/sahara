#!/bin/bash
while read -r last_line
do
cpu=$(echo "$last_line" | cut -d' ' -f1 | cut -d'=' -f2)
mem=$(echo "$last_line" | cut -d' ' -f2 | cut -d'=' -f2)
disk=$(echo "$last_line" | cut -d' ' -f3 | cut -d'=' -f2)
load=$(echo "$last_line" | cut -d' ' -f4 | cut -d'=' -f2)
failed=$(echo "$last_line" | cut -d' ' -f5 | cut -d'=' -f2)
ports=$(echo "$last_line" | cut -d' ' -f6 | cut -d'=' -f2)
ucpu=$(echo "$last_line" | cut -d' ' -f7 | cut -d'=' -f2)
files=$(echo "$last_line" | cut -d' ' -f8 | cut -d'=' -f2)
write=$(echo "$last_line" | cut -d' ' -f9 | cut -d'=' -f2)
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
 echo "{\"cpu\": $cpu, \"memory\": $mem, \"disk\": $disk, \"load\": $load, \"mood\": \"$mood\", \"security\": {\"failed_logins\": ${failed:-0}, \"new_ports\": ${ports:-0}, \"unknown_high_cpu\": ${ucpu:-0}, \"changed_files\": ${files:-0}, \"writable_code_files\": ${write:-0}}}" > status.json 
echo "$cpu,$mem,$disk,$load" >> brain/history.csv
done
