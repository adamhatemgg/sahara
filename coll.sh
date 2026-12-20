#!/bin/bash

while true
do
    CPU=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}')

    MEMORY=$(free | awk '/Mem:/ {
        printf "%.2f", $3/$2*100
    }')

    DISK=$(df / | awk 'NR==2 {print $5}' | tr -d '%')

    LOAD=$(awk '{print $1}' /proc/loadavg)

    echo "CPU=$CPU MEM=$MEMORY DISK=$DISK LOAD=$LOAD"

    sleep 5
done