#!/bin/bash
set -euo pipefail

if [ "$EUID" -eq 0 ];
then
   echo "Error: don't run checks.sh as root." >&2
   exit 1
fi

Sec_Dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
Script_Dir="$Sec_Dir"

Ports_Baseline="$Sec_Dir/ports.baseline"
Files_Baseline="$Sec_Dir/baseline.sha256"
Proc_Allowlist="$Sec_Dir/proc_allowlist.txt"

Cpu_Thereshold=50
Interval=5

mkdir -p "$Sec_Dir"

if [ ! -f "$Ports_Baseline" ];
then
   ss -tuln | awk 'NR>1 {print $1, $5}' | LC_ALL=C sort -u > "$Ports_Baseline"
   echo "Created ports baseline: $Ports_Baseline" >&2
fi

if [ ! -f "$Proc_Allowlist" ];
then
  printf "sshd\nnginx\npython3\nnode\nsystemd\nbash\n" > "$Proc_Allowlist"
   echo "Created process allowlist: $Proc_Allowlist" >&2
fi

if [ ! -f "$Files_Baseline" ];
then
   (cd "$Script_Dir" && sha256sum index.html script.js style.css coll.sh > "$Files_Baseline")
   echo "Created Files Baseline: $Files_Baseline" >&2
fi

check_failed_logins(){
 local count=0
 if command -v journalctl >/dev/null 2>&1;
 then
   count=$(journalctl --since "10 minutes ago" -u ssh -u sshd 2>/dev/null \
     | grep -ciE "failed password|invalid user|authentication failure" || true)
 elif [ -r /var/log/auth.log ];
 then
   count=$(tail -n 500 /var/log/auth.log \
     | grep -ciE "failed password|invalid user|authentication failure" || true)
 fi
 echo "${count:-0}"
}

check_new_ports(){
   local count=0
   if [ -f "$Ports_Baseline" ];
   then
       count=$(LC_ALL=C comm -13 "$Ports_Baseline" <(ss -tuln | awk 'NR>1 {print $1, $5}' | LC_ALL=C sort -u) | wc -l | tr -d ' ')
   fi
   echo "${count:-0}"
}

check_unknown_high_cpu() {
 local count=0
 if [ -f "$Proc_Allowlist" ];
 then
   count=$(ps -eo comm=,%cpu= --no-headers | awk -v thr="$Cpu_Thereshold" '
     NR==FNR { allow[$1]=1; next }
     ($2+0) >= thr && !($1 in allow) { c++ }
     END { print c+0 }
   ' "$Proc_Allowlist" -)
 fi
 echo "${count:-0}"
}

check_changed_files(){
   local count=0
   if [ -f "$Files_Baseline" ];
   then
      count=$(cd "$Script_Dir" && sha256sum -c "$Files_Baseline" 2>/dev/null | grep -cv ": OK$" || true)   
   fi
   echo "${count:-0}"
}

check_read_code(){
   local Writable=0
   for f in "$Script_Dir/index.html" "$Script_Dir/script.js" "$Script_Dir/style.css" "$Script_Dir/coll.sh" "$Files_Baseline" "$Ports_Baseline";
   do
       if [ -w "$f" ];
       then
           Writable=$((Writable + 1))
       fi
   done
   echo "$Writable"
}

while true;
do
   CPU=$(top -bn1 | awk '/Cpu\(s\)/ {print $2}')
  MEMORY=$(free | awk '/Mem:/ {printf "%.2f",$3/$2*100}')
   DISK=$(df / | awk 'NR==2 {print $5}' | tr -d "%")
   LOAD=$(awk '{print $1}' /proc/loadavg)

   FAILED_LOGINS=$(check_failed_logins)
   NEW_PORTS=$(check_new_ports)
   UNKNOWN_HIGH_CPU=$(check_unknown_high_cpu)
   CHANGED_FILES=$(check_changed_files)
   WRITABLE_FILES=$(check_read_code)

   echo "CPU=${CPU:-0} MEM=${MEMORY:-0} DISK=${DISK:-0} LOAD=${LOAD:-0} FAILED_LOGINS=$FAILED_LOGINS NEW_PORTS=$NEW_PORTS UNKNOWN_CPU=$UNKNOWN_HIGH_CPU CHANGED_FILES=$CHANGED_FILES WRITABLE_CODE=$WRITABLE_FILES"

   sleep "$Interval"
done
