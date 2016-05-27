#!/bin/bash
#
# This script checks if a mysql igalera server is healthy running on localhost.
# It will return:
# "HTTP/1.x 200 OK" (if mysql is running smoothly)
# - OR -
# "HTTP/1.x 500 Internal Server Error" (else)
#
# The purpose of this script is make haproxy capable of monitoring mysql galera
# properly
#

MYSQL_SOCK="/var/lib/mysql/mysql.sock"
MYSQL_USERNAME="haproxy"
MYSQL_OPTS="-N -q -A"
TMP_FILE="/dev/shm/mysqlchk.$$.out"
ERR_FILE="/dev/shm/mysqlchk.$$.err"
FORCE_FAIL="/dev/shm/proxyoff"
MYSQL_BIN="/usr/bin/mysql"
CHECK_QUERY="SHOW GLOBAL STATUS WHERE variable_name='wsrep_local_state'"

preflight_check() {
    for I in "$TMP_FILE" "$ERR_FILE"; do
        if [ -f "$I" ]; then
            if [ ! -w $I ]; then
                echo "HTTP/1.1 503 Service Unavailable"
                echo "Content-Type: Content-Type: text/plain"
                echo
                echo "Cannot write to $I"
                echo
                exit 1
            fi
        fi
    done
}

return_ok() {
    echo "HTTP/1.1 200 OK"
    echo "Content-Type: text/html"
    echo "Content-Length: 43"
    echo
    echo "<html><body>MySQL is running.</body></html>"
    echo
    rm $ERR_FILE $TMP_FILE
    exit 0
}

return_fail() {
    echo "HTTP/1.1 503 Service Unavailable"
    echo "Content-Type: text/html"
    echo "Content-Length: 42"
    echo
    echo "<html><body>MySQL is *down*.</body></html>"
    echo
    rm $ERR_FILE $TMP_FILE
    exit 1
}

preflight_check

if [ -f "$FORCE_FAIL" ]; then
    echo "$FORCE_FAIL found" >$ERR_FILE
    return_fail
fi

$MYSQL_BIN $MYSQL_OPTS -S $MYSQL_SOCK -u $MYSQL_USERNAME -e "$CHECK_QUERY" >$TMP_FILE 2>$ERR_FILE || return_fail
status=`cat $TMP_FILE | awk '{ print $2 }'`

if [ $status -ne 4 ]; then
    return_fail
fi

return_ok
