#!/bin/sh
### BEGIN INIT INFO
# Provides:          quickcart
# Required-Start:
# Required-Stop:
# Default-Start:     2 3 4 5
# Default-Stop:      0 1 6
# Short-Description: The QuickCart shop
### END INIT INFO
export QUICKCART_HOME=/srv/quickcart
PID=/run/quickcart.pid
start() { start-stop-daemon --start --quiet --background --make-pidfile --pidfile $PID --chuid quickcart --exec /usr/local/bin/python3 -- /opt/quickcart/shop.py; }
stop() { start-stop-daemon --stop --quiet --oknodo --retry 5 --remove-pidfile --pidfile $PID; }
status() { start-stop-daemon --status --pidfile $PID; }
case "$1" in
  start) start; sleep 1; status && echo "quickcart is running" ;;
  stop) stop; echo "quickcart is stopped" ;;
  restart) stop; start; sleep 1; if status; then echo "quickcart is running"; else echo "quickcart did not start"; exit 1; fi ;;
  status) if status; then echo "quickcart is running"; else echo "quickcart is stopped"; exit 3; fi ;;
  *) echo "Use: service quickcart start|stop|restart|status"; exit 2 ;;
esac
