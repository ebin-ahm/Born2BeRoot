#!/bin/bash

ARCH=$(uname -a)

PCPU=$(grep "physical id" /proc/cpuinfo | sort -u | wc -l)
VCPU=$(grep -c "^processor" /proc/cpuinfo)

RAM_TOTAL=$(free -m | awk '/Mem:/ {print $2}')
RAM_USED=$(free -m | awk '/Mem:/ {print $3}')
RAM_PERC=$(free -m | awk '/Mem:/ {printf("%.2f%%"), $3/$2*100}')

DISK_TOTAL=$(df -Bg --total | awk '/total/ {print $2}')
DISK_USED=$(df -Bg --total | awk '/total/ {print $3}')
DISK_PERC=$(df -Bg --total | awk '/total/ {print $5}')

CPU_LOAD=$(top -bn1 | awk '/Cpu\(s\)/ {printf("%.1f%%"), 100 - $8}')

LAST_BOOT=$(who -b | awk '{print $3 " " $4}')

LVM=$(if lsblk | grep -q "lvm"; then echo "yes"; else echo "no"; fi)

TCP=$(ss -tan state established | tail -n +2 | wc -l)

USER_LOG=$(who | wc -l)

IP_ADDR=$(ip -4 addr show | awk '/inet / {print $2}' | cut -d/ -f1 | head -n 1)
MAC_ADDR=$(ip link show | awk '/link\/ether/ {print $2}' | head -n 1)

SUDO_LOG=$(grep -a "COMMAND" /var/log/sudo.log 2>/dev/null | wc -l)
if [ "$SUDO_LOG" -eq 0 ] && [ -f /var/log/sudo/sudo.log ]; then
  SUDO_LOG=$(grep -a "COMMAND" /var/log/sudo/sudo.log 2>/dev/null | wc -l)
fi

wall "-------------------------------------------------------------
Architecture    : $ARCH
Physical CPUs   : $PCPU
Virtual CPUs    : $VCPU
Memory Usage    : ${RAM_USED}/${RAM_TOTAL}MB ($RAM_PERC)
Disk Usage      : ${DISK_USED}/${DISK_TOTAL} ($DISK_PERC)
CPU Load        : $CPU_LOAD
Last Boot       : $LAST_BOOT
LVM use         : $LVM
TCP Connections : $TCP ESTABLISHED
Users logged    : $USER_LOG
Network         : $IP_ADDR ($MAC_ADDR)
Sudo            : $SUDO_LOG commands used
-------------------------------------------------------------"
