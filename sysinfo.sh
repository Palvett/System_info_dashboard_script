#!/bin/bash

MODE="verbose" # Default
while [[ $# -gt 0 ]]; do
  case "$1" in
    --compact) MODE="compact"; shift ;;
    --verbose) MODE="verbose"; shift ;;
  esac
done

exec > >(tee -a sysinfo.log)

# gathering the info that was processed to stay intact to decide mode
read -r total used free _ _ _ < <(free -m | grep "Mem:")
read -r d_total d_used d_free d_perc _ < <(df -h / | tail -n 1)
d_num=${d_perc%\%} 
Total_Proc=$(ps -e | wc -l)

RED='\033[0;31m'
NC='\033[0m'

if [ "$MODE" == "compact" ]; then
    echo -e "$(date +%T) | RAM: ${used}/${total}MB | Disk: $d_perc | Procs: $((Total_Proc - 1))"
else
#verbose mode
    echo -e "\n========SYSTEM IDENTITY========="
    echo "current_user: $(whoami)"
    echo "Hostname:     $(hostname)"
    echo "Date/Time:    $(date)"

    # uptime
    uptime_string=$(uptime -p)
    echo -e "\n----------Uptime----------------"
   
    echo "$uptime_string"

    #Memory Usage
    echo -e "\n----------Memory Usage----------"
    read -r total used free _ _ _ < <(free -m | grep "Mem:")

    echo "Total Memory: ${total} MB"
    echo "Used Memory:  ${used} MB"
    echo "Free Memory:  ${free} MB"

    #Disk Space
    echo -e "\n------------------ Disk Space ---------------"
    read -r d_total d_used d_free d_perc _ < <(df -h / | tail -n 1)

    d_num=${d_perc%\%}
    if [ "$d_num" -ge 80 ]; then
        echo -e "Total Disk:  $d_total"
        echo -e "Used Disk:   ${RED}${d_used} (${d_perc})${NC}  <-- Warning: low disc"
        echo -e "Free Disk:   $d_free"
    else
        echo "Total Disk:  $d_total"
        echo "Used Disk:   $d_used ($d_perc)"
        echo "Free Disk:   $d_free"
    fi 

#Processes
    echo -e "\n----------Processes-------------"
    Total_Proc=$(ps -e | wc -l)
    echo "Total Processes: $((Total_Proc - 1))"

    echo -e "\n     Top 5 Memory Consumers"
    echo "--------------------------------"
    echo "  Mem (MB) |  Process Name  "
    echo "--------------------------------"

    ps aux | sort -nrk 4 | head -n 5 |
    awk '{printf "  %-12.2f |  %-s\n",$6/1024,$11}'
    echo "================================================="
fi
