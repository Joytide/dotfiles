#!/bin/sh
[ -n "$1" ] || { printf 'Usage: %s <file>\n' "$0" >&2; exit 2; }
[ -f "$1" ] || { printf 'File not found: %s\n' "$1" >&2; exit 3; }

mkdir -p targets

extract() {
    port=$1
    name=$2
    tmp=$(mktemp)
    cat "$file" | grep "Open " | grep ":$port" | awk '{print $2}' | awk -F':' '{print $1}' | sort -u > "$tmp"
    if [ -s "$tmp" ]; then
        cat "$tmp" >> "targets/$name.ip"
        sort -u -o "targets/$name.ip" "targets/$name.ip"
    fi
    rm -f "$tmp"
}

file="$1"
extract 21 ftp
extract 22 ssh
extract 23 telnet
extract 80 http
extract 88 kerberos
extract 102 s7
extract 443 https
extract 445 smb
extract 502 modbus
extract 1433 mssql
extract 2049 nfs
extract 3306 mysql
extract 3389 rdp
extract 5900 vnc
extract 6379 redis
extract 8000 8000
extract 8080 8080
extract 44818 enip
extract 47808 bacnet
extract 135 rpc
extract 20000 dnp3
extract 2404 iec104
extract 1911 niagara
extract 4840 opcua
extract 9600 omron
