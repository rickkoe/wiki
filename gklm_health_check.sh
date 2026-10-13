#!/bin/bash
#
# GKLM Health Check
#
# Validates:
#   - DB2 Service
#   - GKLM Service
#   - Liberty Server
#   - Port 9443
#   - Root-owned files
#

LIBERTY_DIR="/opt/IBM/WebSphere/Liberty/usr/servers/gklm51server"

echo "==========================================="
echo "GKLM HEALTH CHECK"
echo "==========================================="
echo

#
# DB2 Service
#
echo "=== DB2 Service ==="
systemctl is-active db2c_klmdb51.service

echo
systemctl status db2c_klmdb51.service --no-pager -l | head -10

echo
echo "=== DB2 Processes ==="
ps -ef | grep db2sysc | grep -v grep

echo
echo "==========================================="
echo

#
# GKLM Service
#
echo "=== GKLM Service ==="
systemctl is-active wasgklm51.service

echo
systemctl status wasgklm51.service --no-pager -l | head -15

echo
echo "==========================================="
echo

#
# Liberty Server
#
echo "=== Liberty Status ==="
su - klmdb51 -c "/opt/IBM/WebSphere/Liberty/bin/server status gklm51server"

echo
echo "==========================================="
echo

#
# Port Checks
#
echo "=== Port Validation ==="

echo
echo "GUI Port (9443)"
ss -tulnp | grep 9443

echo
echo "KMIP Port (5696)"
ss -tulnp | grep 5696

echo
echo "==========================================="
echo

#
# Root-owned file check
#
echo "=== Root-Owned File Check ==="

ROOTFILES=$(find ${LIBERTY_DIR} -user root | wc -l)

if [ "$ROOTFILES" -eq 0 ]; then
    echo "PASS - No root-owned files found."
else
    echo "WARNING - Root-owned files detected:"
    find ${LIBERTY_DIR} -user root
fi

echo
echo "==========================================="
echo

#
# GUI URL Check
#
echo "=== GUI Test ==="

curl -k -s https://localhost:9443/ibm/GKLM/ | grep -i "IBM Guardium Key Lifecycle Manager"

if [ $? -eq 0 ]; then
    echo "PASS - GKLM GUI responding."
else
    echo "FAIL - GKLM GUI not responding."
fi

echo
echo "==========================================="
echo "Validation Complete"
echo "==========================================="